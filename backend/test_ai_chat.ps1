# Test AI Chat Endpoint
# PowerShell script to test the fixed AI chat implementation

Write-Host "Testing AI Chat Endpoint..." -ForegroundColor Green

# Test 1: English Chat
Write-Host "`n1. Testing English Chat:" -ForegroundColor Yellow
try {
    $body1 = @{
        message = "Hello, how are you?"
        language = "English"
    } | ConvertTo-Json
    
    $response1 = Invoke-RestMethod -Uri "http://localhost:5000/api/ai-chat" -Method Post -ContentType "application/json" -Body $body1
    Write-Host "Request: Hello, how are you? (English)" -ForegroundColor Cyan
    Write-Host "Response: $($response1.reply)" -ForegroundColor Green
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 2: Hindi Chat
Write-Host "`n2. Testing Hindi Chat:" -ForegroundColor Yellow
try {
    $body2 = @{
        message = "namaste"
        language = "Hindi"
    } | ConvertTo-Json
    
    $response2 = Invoke-RestMethod -Uri "http://localhost:5000/api/ai-chat" -Method Post -ContentType "application/json" -Body $body2
    Write-Host "Request: namaste (Hindi)" -ForegroundColor Cyan
    Write-Host "Response: $($response2.reply)" -ForegroundColor Green
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 3: Spanish Chat
Write-Host "`n3. Testing Spanish Chat:" -ForegroundColor Yellow
try {
    $body3 = @{
        message = "Hola, ¿cómo estás?"
        language = "Spanish"
    } | ConvertTo-Json
    
    $response3 = Invoke-RestMethod -Uri "http://localhost:5000/api/ai-chat" -Method Post -ContentType "application/json" -Body $body3
    Write-Host "Request: Hola, ¿cómo estás? (Spanish)" -ForegroundColor Cyan
    Write-Host "Response: $($response3.reply)" -ForegroundColor Green
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 4: Error Handling (Missing message)
Write-Host "`n4. Testing Error Handling (Missing message):" -ForegroundColor Yellow
try {
    $body4 = @{
        language = "English"
    } | ConvertTo-Json
    
    $response4 = Invoke-RestMethod -Uri "http://localhost:5000/api/ai-chat" -Method Post -ContentType "application/json" -Body $body4
    Write-Host "Response: $($response4)" -ForegroundColor Green
} catch {
    Write-Host "Expected Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 5: Error Handling (Missing language)
Write-Host "`n5. Testing Error Handling (Missing language):" -ForegroundColor Yellow
try {
    $body5 = @{
        message = "Hello"
    } | ConvertTo-Json
    
    $response5 = Invoke-RestMethod -Uri "http://localhost:5000/api/ai-chat" -Method Post -ContentType "application/json" -Body $body5
    Write-Host "Response: $($response5)" -ForegroundColor Green
} catch {
    Write-Host "Expected Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nAI Chat Testing Complete!" -ForegroundColor Green
