import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../models/call_session.dart';
import '../services/socket_service.dart';
import '../services/webrtc_service.dart';
import '../config/app_config.dart';

class CallProvider with ChangeNotifier {
  CallSession? _currentCall;
  WebRTCService? _webrtcService;
  bool _isInCall = false;
  bool _isOutgoingCall = false;
  bool _isMuted = false;
  String? _error;

  MediaStream? _localStream;
  MediaStream? _remoteStream;

  CallSession? get currentCall => _currentCall;
  bool get isInCall => _isInCall;
  bool get isOutgoingCall => _isOutgoingCall;
  bool get isMuted => _isMuted;
  String? get error => _error;
  MediaStream? get localStream => _localStream;
  MediaStream? get remoteStream => _remoteStream;

  void initialize() {
    // Listen for incoming calls
    SocketService.on(AppConfig.EVENT_NEW_CALL, (data) {
      _handleIncomingCall(data);
    });

    // Listen for call answered
    SocketService.on(AppConfig.EVENT_CALL_ANSWERED, (data) {
      _handleCallAnswered(data);
    });

    // Listen for call rejected
    SocketService.on(AppConfig.EVENT_CALL_REJECTED, (data) {
      _handleCallRejected(data);
    });

    // Listen for call ended
    SocketService.on(AppConfig.EVENT_CALL_ENDED, (data) {
      _handleCallEnded(data);
    });

    // Listen for ICE candidates
    SocketService.on(AppConfig.EVENT_ICE_CANDIDATE, (data) {
      _handleICECandidate(data);
    });

    // Listen for call errors
    SocketService.on(AppConfig.EVENT_CALL_ERROR, (data) {
      _error = data['message'] ?? 'Call error occurred';
      notifyListeners();
    });
  }

  Future<void> initiateCall(String calleeUsername) async {
    try {
      _isOutgoingCall = true;
      _isInCall = true;
      notifyListeners();

      // Initialize WebRTC
      _webrtcService = WebRTCService(
        onLocalStream: (stream) {
          _localStream = stream;
          notifyListeners();
        },
        onRemoteStream: (stream) {
          _remoteStream = stream;
          notifyListeners();
        },
        onIceCandidate: (candidate) {
          // Send ICE candidate to peer via socket
          if (_currentCall != null) {
            SocketService.sendICECandidate(
              _isOutgoingCall ? _currentCall!.calleeId : _currentCall!.callerId,
              {
                'candidate': candidate.candidate,
                'sdpMid': candidate.sdpMid,
                'sdpMLineIndex': candidate.sdpMLineIndex,
              },
            );
          }
        },
      );

      await _webrtcService!.initialize();

      // Create offer
      final offer = await _webrtcService!.createOffer();

      // Send call initiation via socket
      SocketService.initiateCall(calleeUsername, {
        'type': offer.type,
        'sdp': offer.sdp,
      });
    } catch (e) {
      _error = 'Failed to initiate call: $e';
      _isInCall = false;
      _isOutgoingCall = false;
      notifyListeners();
    }
  }

  Future<void> answerCall() async {
    if (_currentCall == null) return;

    try {
      // Initialize WebRTC
      _webrtcService = WebRTCService(
        onLocalStream: (stream) {
          _localStream = stream;
          notifyListeners();
        },
        onRemoteStream: (stream) {
          _remoteStream = stream;
          notifyListeners();
        },
        onIceCandidate: (candidate) {
          if (_currentCall != null) {
            SocketService.sendICECandidate(
              _currentCall!.callerId,
              {
                'candidate': candidate.candidate,
                'sdpMid': candidate.sdpMid,
                'sdpMLineIndex': candidate.sdpMLineIndex,
              },
            );
          }
        },
      );

      await _webrtcService!.initialize();

      // Create answer
      final answer = await _webrtcService!.createAnswer();

      // Send answer via socket
      SocketService.answerCall(
        _currentCall!.id,
        _currentCall!.callerId,
        {
          'type': answer.type,
          'sdp': answer.sdp,
        },
      );

      _isInCall = true;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to answer call: $e';
      notifyListeners();
    }
  }

  void rejectCall() {
    if (_currentCall == null) return;

    SocketService.rejectCall(_currentCall!.id, _currentCall!.callerId);
    _clearCall();
  }

  void endCall() {
    if (_currentCall == null) return;

    SocketService.endCall(
      _currentCall!.id,
      _isOutgoingCall ? _currentCall!.calleeId : _currentCall!.callerId,
    );
    _clearCall();
  }

  void toggleMute() {
    if (_webrtcService != null) {
      _webrtcService!.toggleMute();
      _isMuted = _webrtcService!.isMuted;
      notifyListeners();
    }
  }

  void _handleIncomingCall(dynamic data) {
    _currentCall = CallSession(
      id: data['callSessionId'] ?? '',
      callerId: data['callerId'] ?? '',
      calleeId: '',
      callerUsername: data['callerUsername'] ?? '',
      calleeUsername: '',
      status: 'ringing',
      callerLanguage: data['callerLanguage'] ?? 'en',
      calleeLanguage: data['calleeLanguage'] ?? 'en',
    );

    // Set remote description from offer
    if (data['rtcMessage'] != null) {
      _pendingOffer = RTCSessionDescription(
        data['rtcMessage']['sdp'],
        data['rtcMessage']['type'],
      );
    }

    _isOutgoingCall = false;
    notifyListeners();
  }

  RTCSessionDescription? _pendingOffer;

  Future<void> _handleCallAnswered(dynamic data) async {
    if (data['rtcMessage'] != null && _webrtcService != null) {
      final answer = RTCSessionDescription(
        data['rtcMessage']['sdp'],
        data['rtcMessage']['type'],
      );
      await _webrtcService!.setRemoteDescription(answer);
    }
    notifyListeners();
  }

  void _handleCallRejected(dynamic data) {
    _error = data['message'] ?? 'Call was rejected';
    _clearCall();
  }

  void _handleCallEnded(dynamic data) {
    _clearCall();
  }

  Future<void> _handleICECandidate(dynamic data) async {
    if (data['rtcMessage'] != null && _webrtcService != null) {
      final candidateData = data['rtcMessage'];
      final candidate = RTCIceCandidate(
        candidateData['candidate'],
        candidateData['sdpMid'],
        candidateData['sdpMLineIndex'],
      );
      await _webrtcService!.addIceCandidate(candidate);
    }
  }

  void _clearCall() {
    _webrtcService?.dispose();
    _webrtcService = null;
    _currentCall = null;
    _isInCall = false;
    _isOutgoingCall = false;
    _isMuted = false;
    _localStream = null;
    _remoteStream = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _webrtcService?.dispose();
    super.dispose();
  }
}
