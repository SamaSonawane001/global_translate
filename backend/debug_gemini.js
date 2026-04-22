// Debug script to test Gemini API directly
const { GoogleGenerativeAI } = require('@google/generative-ai');
require('dotenv').config();

async function testGemini() {
  try {
    console.log('Testing Gemini API...');
    console.log('API Key:', process.env.GEMINI_API_KEY ? 'Present' : 'Missing');
    
    const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);
    console.log('GoogleGenerativeAI instance created');
    
    const model = genAI.getGenerativeModel({ model: 'gemini-1.5-flash' });
    console.log('Model instance created');
    
    const prompt = 'You are a helpful assistant. Reply in English: Hello, how are you?';
    console.log('Sending prompt:', prompt);
    
    const result = await model.generateContent(prompt);
    console.log('Response received');
    
    const reply = result.response.text();
    console.log('Reply:', reply);
    
  } catch (error) {
    console.error('Error:', error.message);
    console.error('Full error:', error);
  }
}

testGemini();
