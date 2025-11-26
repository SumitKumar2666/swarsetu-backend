import { BadRequestException, Injectable } from '@nestjs/common';
import axios from 'axios';

@Injectable()
export class TranslationService {
  private readonly CARTESIA_API_URL = process.env.CARTESIA_API_URL;
  private readonly CARTESIA_API_KEY = process.env.CARTESIA_API_KEY;
  private readonly OPENAI_API_URL = process.env.OPENAI_API_URL;
  private readonly GOOGLE_API_KEY = process.env.GOOGLE_API_KEY;
  private readonly GOOGLE_API_URL = process.env.GOOGLE_API_URL;

  async speechToText(audioBase64: string, languageCode: string = 'en-US'): Promise<string> {
    const config = {
      encoding: 'LINEAR16',
      sampleRateHertz: 16000,
      languageCode: languageCode,
    };

    const audio = {
      content: audioBase64,
    };

    const data = {
      config: config,
      audio: audio,
    };

    try {
      const response = await axios.post(`${this.GOOGLE_API_URL}?key=${this.GOOGLE_API_KEY}`, data, {
        headers: {
          'Content-Type': 'application/json',
        },
      });

      const transcription = response.data.results
        .map(result => result.alternatives[0].transcript)
        .join('\n');
      return transcription;
    } catch (error) {
      console.error('Error in speechToText:', error.response?.data || error.message);
      throw new BadRequestException('Error processing speech to text:', error.message);
    }
  }


  async translateText(sourceText: string, sourceLang: string, targetLang: string): Promise<object> {
    const data = {
      model: "gpt-3.5-turbo",
      messages: [{
        role: "system",
        content: "This is a translation task."
      }, {
        role: "user",
        content: `Translate the following text from ${sourceLang} to ${targetLang}: ${sourceText}`
      }]
    };
    
    try {
      const response = await axios.post(`${this.OPENAI_API_URL}/chat/completions`, data, {
        headers: {
          'Authorization': `Bearer ${process.env.OPENAI_API_KEY}`,
          'Content-Type': 'application/json'
        }
      });
      const translatedText = response?.data?.choices[0]?.message?.content.trim();
      return {translatedText};
    } catch (error) {
      throw new Error('Error translating text: ' + error.message);
    }
  }

  // Language-specific voice mappings for Cartesia.ai
  private readonly voiceMap = {
    'en': { model_id: 'sonic-english', voice_id: 'a0e99841-438c-4a64-b679-ae501e7d6091' },
    'es': { model_id: 'sonic-multilingual', voice_id: 'a0e99841-438c-4a64-b679-ae501e7d6091' },
    'fr': { model_id: 'sonic-multilingual', voice_id: 'a0e99841-438c-4a64-b679-ae501e7d6091' },
    'de': { model_id: 'sonic-multilingual', voice_id: 'a0e99841-438c-4a64-b679-ae501e7d6091' },
    'hi': { model_id: 'sonic-multilingual', voice_id: 'a0e99841-438c-4a64-b679-ae501e7d6091' },
    'pt': { model_id: 'sonic-multilingual', voice_id: 'a0e99841-438c-4a64-b679-ae501e7d6091' },
    'zh': { model_id: 'sonic-multilingual', voice_id: 'a0e99841-438c-4a64-b679-ae501e7d6091' },
  };

  async textToSpeech(text: string, languageCode: string = 'en'): Promise<object> {
    const voiceConfig = this.voiceMap[languageCode] || this.voiceMap['en'];

    const data = {
      transcript: text,
      model_id: voiceConfig.model_id,
      voice: {
        mode: "id",
        id: voiceConfig.voice_id
      },
      output_format: {
        container: "raw",
        encoding: "pcm_f32le",
        sample_rate: 44100
      },
      language: languageCode,
    };

    try {
      const response = await axios.post(`${this.CARTESIA_API_URL}/tts/bytes`, data, {
        headers: {
          'Cartesia-Version': '2024-06-10',
          'X-API-Key': this.CARTESIA_API_KEY,
          'Content-Type': 'application/json'
        },
        responseType: 'arraybuffer'
      });
      const buffer = Buffer.from(response.data);
      const audioBase64 = buffer.toString('base64');
      return {audioBase64};
    } catch (error) {
      console.error('Error processing text to speech:', error);
      throw new Error('Error processing text to speech');
    }
  }

  getSupportedLanguages() {
    return {
      languages: [
        { code: 'en', name: 'English', googleCode: 'en-US' },
        { code: 'es', name: 'Spanish', googleCode: 'es-ES' },
        { code: 'fr', name: 'French', googleCode: 'fr-FR' },
        { code: 'de', name: 'German', googleCode: 'de-DE' },
        { code: 'hi', name: 'Hindi', googleCode: 'hi-IN' },
        { code: 'pt', name: 'Portuguese', googleCode: 'pt-PT' },
        { code: 'zh', name: 'Chinese', googleCode: 'zh-CN' },
      ]
    };
  }

}
