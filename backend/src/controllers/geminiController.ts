import { FastifyReply, FastifyRequest } from 'fastify';
import { GeminiService } from '../services/geminiService';

let geminiService: GeminiService | null = null;
function getGeminiService() {
  if (!geminiService) {
    geminiService = new GeminiService(process.env.GEMINI_API_KEY || '');
  }
  return geminiService;
}

function mapGeminiError(error: any) {
  const raw = (error?.message || '').toString();
  const lower = raw.toLowerCase();

  if (lower.includes('429') || lower.includes('quota') || lower.includes('rate limit')) {
    return {
      statusCode: 429,
      message:
        'AI service quota exceeded. Please try again later or use another Gemini API key/project with available quota.',
    };
  }

  if (lower.includes('api key') || lower.includes('permission denied')) {
    return {
      statusCode: 401,
      message: 'Gemini API key is invalid or missing permissions.',
    };
  }

  return {
    statusCode: 500,
    message: raw || 'Gemini request failed.',
  };
}

function isQuotaError(error: any) {
  const raw = (error?.message || '').toString().toLowerCase();
  return raw.includes('429') || raw.includes('quota') || raw.includes('rate limit');
}

type TranslateBody = {
  text: string;
  inputLanguage: string;
  outputLanguage: string;
};

type AIChatBody = {
  message: string;
  language: string;
};

type DetectLanguageBody = {
  text: string;
};

export const translateController = async (
  req: FastifyRequest<{ Body: TranslateBody }>,
  reply: FastifyReply
) => {
  const { text, inputLanguage, outputLanguage } = req.body;
  try {
    if (!text || !inputLanguage || !outputLanguage) {
      return reply.status(400).send({
        message: 'text, inputLanguage and outputLanguage are required.',
      });
    }

    const translatedText = await getGeminiService().translateText({
      text,
      inputLanguage,
      outputLanguage,
    });

    return reply.send({ translatedText });
  } catch (error: any) {
    req.log.error(error);
    const mapped = mapGeminiError(error);
    return reply.status(mapped.statusCode).send({ message: mapped.message });
  }
};

export const aiChatController = async (
  req: FastifyRequest<{ Body: AIChatBody }>,
  reply: FastifyReply
) => {
  const { message, language } = req.body;
  try {
    if (!message || !language) {
      return reply.status(400).send({
        message: 'message and language are required.',
      });
    }

    const replyText = await getGeminiService().chatReply({
      message,
      language,
    });
    return reply.send({ reply: replyText });
  } catch (error: any) {
    console.error('AI Chat Error:', error);
    if (isQuotaError(error)) {
      return reply.send({
        reply:
          'AI service is busy right now due to quota limits. Please try again after some time.',
      });
    }
    const mapped = mapGeminiError(error);
    return reply.status(mapped.statusCode).send({ message: mapped.message });
  }
};

export const detectLanguageController = async (
  req: FastifyRequest<{ Body: DetectLanguageBody }>,
  reply: FastifyReply
) => {
  try {
    const { text } = req.body;
    if (!text) {
      return reply.status(400).send({ message: 'text is required.' });
    }

    const language = await getGeminiService().detectLanguage(text);
    return reply.send({ language });
  } catch (error: any) {
    req.log.error(error);
    if (isQuotaError(error)) {
      return reply.send({ language: 'English' });
    }
    const mapped = mapGeminiError(error);
    return reply.status(mapped.statusCode).send({ message: mapped.message });
  }
};
