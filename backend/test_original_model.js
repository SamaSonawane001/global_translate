// Test the original model that was in the code
const { GoogleGenerativeAI } = require('@google/generative-ai');
require('dotenv').config();

async function testOriginalModel() {
  try {
    console.log('Testing original model from code...');
    
    const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);
    
    // Try the original model that was in the code
    const model = genAI.getGenerativeModel({ model: 'gemini-2.0-flash' });
    console.log('Model instance created for gemini-2.0-flash');
    
    const prompt = 'You are a helpful assistant. Reply in English: Hello, how are you?';
    console.log('Sending prompt:', prompt);
    
    const result = await model.generateContent(prompt);
    console.log('Response received');
    
    const reply = result.response.text();
    console.log('Reply:', reply);
    
  } catch (error) {
    console.error('Error with gemini-2.0-flash:', error.message);
    
    // Try other common models
    const models = [
      'gemini-1.5-flash',
      'gemini-pro',
      'gemini-1.5-pro'
    ];
    
    for (const modelName of models) {
      try {
        console.log(`\nTrying ${modelName}...`);
        const model = genAI.getGenerativeModel({ model: modelName });
        const result = await model.generateContent('Hello');
        const reply = result.response.text();
        console.log(`SUCCESS with ${modelName}: ${reply.substring(0, 50)}...`);
        return;
      } catch (err) {
        console.log(`FAILED ${modelName}: ${err.message.substring(0, 100)}...`);
      }
    }
  }
}

testOriginalModel();
