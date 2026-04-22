// Test correct Gemini model names
const { GoogleGenerativeAI } = require('@google/generative-ai');
require('dotenv').config();

async function testCorrectModels() {
  try {
    console.log('Testing correct Gemini model names...');
    
    const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);
    
    // These are the correct model names for the current API
    const modelsToTest = [
      'gemini-1.5-flash-latest',
      'gemini-1.5-pro-latest',
      'gemini-1.5-flash-001',
      'gemini-1.5-pro-001',
      'gemini-1.5-flash-002',
      'gemini-1.5-pro-002'
    ];
    
    for (const modelName of modelsToTest) {
      try {
        console.log(`Testing model: ${modelName}`);
        const model = genAI.getGenerativeModel({ model: modelName });
        const result = await model.generateContent('Hello, reply briefly');
        const reply = result.response.text();
        console.log(`SUCCESS: ${modelName} - ${reply.substring(0, 50)}...`);
        console.log(`This model works! Using: ${modelName}`);
        return modelName;
      } catch (error) {
        console.log(`FAILED: ${modelName} - ${error.message.substring(0, 100)}...`);
      }
    }
    
    console.log('No working models found. Checking API key validity...');
    
  } catch (error) {
    console.error('Error:', error.message);
  }
}

testCorrectModels();
