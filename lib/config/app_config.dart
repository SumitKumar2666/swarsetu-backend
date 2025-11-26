class AppConfig {
  // Backend API configuration
  static const String API_BASE_URL = 'http://localhost:3000';
  static const String SOCKET_URL = 'http://localhost:3000';

  // API Endpoints
  static const String SIGNUP_ENDPOINT = '/user/signup';
  static const String LOGIN_ENDPOINT = '/auth/login';
  static const String USER_BY_USERNAME_ENDPOINT = '/user/username';
  static const String SUPPORTED_LANGUAGES_ENDPOINT = '/translation/supported-languages';
  static const String CALL_HISTORY_ENDPOINT = '/call/user';

  // WebSocket Events
  static const String EVENT_CONNECTED = 'connected';
  static const String EVENT_CALL = 'call';
  static const String EVENT_NEW_CALL = 'newCall';
  static const String EVENT_ANSWER_CALL = 'answerCall';
  static const String EVENT_CALL_ANSWERED = 'callAnswered';
  static const String EVENT_REJECT_CALL = 'rejectCall';
  static const String EVENT_CALL_REJECTED = 'callRejected';
  static const String EVENT_END_CALL = 'endCall';
  static const String EVENT_CALL_ENDED = 'callEnded';
  static const String EVENT_ICE_CANDIDATE = 'ICEcandidate';
  static const String EVENT_USER_STATUS = 'user:status';
  static const String EVENT_CALL_ERROR = 'call:error';

  // App Constants
  static const String APP_NAME = 'SwarSetu';
  static const String TOKEN_KEY = 'auth_token';
  static const String USER_KEY = 'user_data';

  // Default values
  static const String DEFAULT_LANGUAGE = 'en';
}
