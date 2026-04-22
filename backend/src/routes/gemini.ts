import { FastifyInstance } from 'fastify';
import {
  aiChatController,
  detectLanguageController,
  translateController,
} from '../controllers/geminiController';

export default async function geminiRoutes(app: FastifyInstance) {
  app.post('/translate', translateController);
  app.post('/ai-chat', aiChatController);
  app.post('/chat/ai', aiChatController);
  app.post('/detect-language', detectLanguageController);
}
