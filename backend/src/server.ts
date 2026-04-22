import 'dotenv/config';
import Fastify from 'fastify';
import cors from '@fastify/cors';
import { connectDB } from './config/db';
// import authRoutes from './routes/auth';
import geminiRoutes from './routes/gemini';

const app = Fastify({ logger: true });
app.register(cors, {
  origin: true,
});

app.get('/health', async () => {
  return { status: 'ok' };
});

// app.register(authRoutes, { prefix: '/api/auth' });
app.register(geminiRoutes, { prefix: '/api' });

const start = async () => {
  try {
    await connectDB();
    await app.listen({
      port: Number(process.env.PORT || 5000),
      host: '0.0.0.0',
    });
  } catch (err) {
    app.log.error(err);
    process.exit(1);
  }
};

start();