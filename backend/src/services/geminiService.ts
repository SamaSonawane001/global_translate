import { GoogleGenerativeAI } from '@google/generative-ai';
import { translate as googleTranslate } from '@vitalets/google-translate-api';

type ChatHistoryItem = {
  role: 'user' | 'assistant';
  message: string;
};

export class GeminiService {
  private readonly model;

  constructor(apiKey: string) {
    if (!apiKey) {
      throw new Error('GEMINI_API_KEY is missing in environment.');
    }

    const genAI = new GoogleGenerativeAI(apiKey);
    this.model = genAI.getGenerativeModel({ model: 'gemini-2.0-flash' });
  }

  async translateText(params: {
    text: string;
    inputLanguage: string;
    outputLanguage: string;
  }): Promise<string> {
    const { text, inputLanguage, outputLanguage } = params;
    const prompt =
      `Translate this text from ${inputLanguage} to ${outputLanguage}: ${text}\n` +
      'Return only translated text with natural tone.';

    try {
      const result = await this.model.generateContent(prompt);
      const translatedText = result.response.text().trim();
      if (!translatedText) {
        throw new Error('Gemini returned empty translation.');
      }
      return translatedText;
    } catch (error: any) {
      const raw = (error?.message || '').toString().toLowerCase();
      const quotaError =
        raw.includes('429') || raw.includes('quota') || raw.includes('rate limit');
      if (!quotaError) {
        throw error;
      }

      try {
        const fallback = await googleTranslate(text, {
          from: this.toSourceIsoCode(inputLanguage),
          to: this.toTargetIsoCode(outputLanguage),
        });
        const fallbackText = (fallback.text || '').trim();
        if (fallbackText) {
          return fallbackText;
        }
      } catch (_) {
        // Try secondary public translator endpoint below.
      }

      try {
        const libreText = await this.translateViaLibre({
          text,
          sourceLanguage: inputLanguage,
          targetLanguage: outputLanguage,
        });
        if (libreText) {
          return libreText;
        }
      } catch (_) {
        // fall through to original Gemini quota error
      }
      try {
        const myMemoryText = await this.translateViaMyMemory({
          text,
          sourceLanguage: inputLanguage,
          targetLanguage: outputLanguage,
        });
        if (myMemoryText) {
          return myMemoryText;
        }
      } catch (_) {
        // fall through to original Gemini quota error
      }
      throw error;
    }
  }

  async chatReply(params: {
    message: string;
    language: string;
    history?: ChatHistoryItem[];
  }): Promise<string> {
    const { message, language, history = [] } = params;
    
    // Simple and safe prompt as requested
    const prompt = `You are a helpful assistant. Reply in ${language}: ${message}`;

    try {
      const result = await this.model.generateContent(prompt);
      const reply = result.response.text().trim();
      if (!reply) {
        throw new Error('Gemini returned empty chat reply.');
      }
      return reply;
    } catch (error: any) {
      console.error('Gemini API Error:', error);
      
      // Handle quota exceeded specifically
      if (error.message.includes('quota') || error.message.includes('429') || error.message.includes('Too Many Requests')) {
        throw new Error('AI service quota exceeded. Please check your Gemini API key billing settings at https://ai.google.dev/');
      }
      
      throw error;
    }
  }

  async detectLanguage(text: string): Promise<string> {
    const prompt =
      `Detect the language of this text and return only the language name: ${text}`;
    const result = await this.model.generateContent(prompt);
    const language = result.response.text().trim();
    if (!language) {
      throw new Error('Gemini returned empty language detection.');
    }
    return language;
  }

  async translateWithDetection(params: {
    text: string;
    sourceLanguage?: string;
    targetLanguage: string;
    autoDetect?: boolean;
  }): Promise<{ translatedText: string; sourceLanguage: string; targetLanguage: string }> {
    const { text, sourceLanguage, targetLanguage, autoDetect = true } = params;
    const detectedLanguage =
      autoDetect || !sourceLanguage ? await this.detectLanguage(text) : sourceLanguage;
    if (detectedLanguage.toLowerCase() === targetLanguage.toLowerCase()) {
      return {
        translatedText: text,
        sourceLanguage: detectedLanguage,
        targetLanguage,
      };
    }

    const translatedText = await this.translateText({
      text,
      inputLanguage: detectedLanguage,
      outputLanguage: targetLanguage,
    });
    return {
      translatedText,
      sourceLanguage: detectedLanguage,
      targetLanguage,
    };
  }

  private toSourceIsoCode(language: string) {
    return this.toIsoCode(language, true);
  }

  private toTargetIsoCode(language: string) {
    return this.toIsoCode(language, false);
  }

  private toIsoCode(language: string, allowAuto: boolean) {
    const map: Record<string, string> = {
      afrikaans: 'af',
      albanian: 'sq',
      amharic: 'am',
      english: 'en',
      hindi: 'hi',
      marathi: 'mr',
      gujarati: 'gu',
      spanish: 'es',
      french: 'fr',
      german: 'de',
      romanian: 'ro',
      dutch: 'nl',
      polish: 'pl',
      swedish: 'sv',
      norwegian: 'no',
      danish: 'da',
      finnish: 'fi',
      czech: 'cs',
      slovak: 'sk',
      slovenian: 'sl',
      croatian: 'hr',
      serbian: 'sr',
      ukrainian: 'uk',
      arabic: 'ar',
      russian: 'ru',
      japanese: 'ja',
      korean: 'ko',
      chinese: 'zh-cn',
      'chinese (simplified)': 'zh-cn',
      'chinese (traditional)': 'zh-tw',
      portuguese: 'pt',
      italian: 'it',
      turkish: 'tr',
      thai: 'th',
      vietnamese: 'vi',
      indonesian: 'id',
      malay: 'ms',
      filipino: 'tl',
      hebrew: 'iw',
      persian: 'fa',
      urdu: 'ur',
      tamil: 'ta',
      telugu: 'te',
      kannada: 'kn',
      malayalam: 'ml',
      bengali: 'bn',
      punjabi: 'pa',
      nepali: 'ne',
      swahili: 'sw',
      greek: 'el',
      hungarian: 'hu',
      lithuanian: 'lt',
      latvian: 'lv',
      estonian: 'et',
      bulgarian: 'bg',
      catalan: 'ca',
      icelandic: 'is',
      irish: 'ga',
      welsh: 'cy',
      basque: 'eu',
      galician: 'gl',
      armenian: 'hy',
      georgian: 'ka',
      kazakh: 'kk',
      uzbek: 'uz',
      mongolian: 'mn',
      lao: 'lo',
      khmer: 'km',
      sinhala: 'si',
      macedonian: 'mk',
      bosnian: 'bs',
      azerbaijani: 'az',
      zulu: 'zu',
    };
    const normalized = language.trim().toLowerCase();
    if (map[normalized] != null) return map[normalized];
    if (allowAuto) return 'auto';
    if (normalized.length >= 2) return normalized.substring(0, 2);
    return 'en';
  }

  private async translateViaLibre(params: {
    text: string;
    sourceLanguage: string;
    targetLanguage: string;
  }) {
    const response = await fetch('https://translate.argosopentech.com/translate', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        q: params.text,
        source: this.toSourceIsoCode(params.sourceLanguage),
        target: this.toTargetIsoCode(params.targetLanguage),
        format: 'text',
      }),
    });
    if (!response.ok) return '';
    const payload = (await response.json()) as { translatedText?: string };
    return (payload.translatedText || '').trim();
  }

  private async translateViaMyMemory(params: {
    text: string;
    sourceLanguage: string;
    targetLanguage: string;
  }) {
    const source = this.toSourceIsoCode(params.sourceLanguage);
    const target = this.toTargetIsoCode(params.targetLanguage);
    const encodedText = encodeURIComponent(params.text);
    const url =
      `https://api.mymemory.translated.net/get?q=${encodedText}` +
      `&langpair=${encodeURIComponent(`${source}|${target}`)}`;
    const response = await fetch(url);
    if (!response.ok) return '';
    const payload = (await response.json()) as {
      responseData?: { translatedText?: string };
    };
    return (payload.responseData?.translatedText || '').trim();
  }
}
