document.addEventListener('DOMContentLoaded', () => {
  const startBtn = document.getElementById('startBtn');
  const stopBtn = document.getElementById('stopBtn');
  const liveText = document.getElementById('liveText');
  const summary = document.getElementById('summary');

  let recognition, finalTranscript = '', startTime;

  if (!('webkitSpeechRecognition' in window) && !('SpeechRecognition' in window)) {
    liveText.textContent = '⚠️ Web Speech API not supported. Please use Chrome or Edge.';
    startBtn.disabled = true;
    return;
  }

  const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
  recognition = new SpeechRecognition();
  recognition.continuous = true;
  recognition.interimResults = true;
  recognition.lang = 'en-US';

  recognition.onresult = (event) => {
    let interim = '';
    for (let i = event.resultIndex; i < event.results.length; ++i) {
      if (event.results[i].isFinal)
        finalTranscript += event.results[i][0].transcript + ' ';
      else
        interim += event.results[i][0].transcript;
    }
    liveText.textContent = finalTranscript + '\n' + interim;
  };

  recognition.onstart = () => {
    startTime = Date.now();
    startBtn.disabled = true;
    stopBtn.disabled = false;
  };

  recognition.onend = () => {
    startBtn.disabled = false;
    stopBtn.disabled = true;
    if (finalTranscript.trim().length > 0)
      sendTranscript(finalTranscript);
  };

  startBtn.addEventListener('click', () => {
    finalTranscript = '';
    liveText.textContent = '';
    summary.textContent = '';
    recognition.start();
  });

  stopBtn.addEventListener('click', () => recognition.stop());

  function sendTranscript(text) {
    const duration = Date.now() - startTime;
    fetch('/transcriptions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
      },
      body: JSON.stringify({ transcript: { content: text, language: 'en', duration_ms: duration } })
    })
    .then(r => r.json())
    .then(data => {
      if (data.summary)
        summary.textContent = data.summary;
      else
        summary.textContent = '❌ Error: ' + (data.errors || []).join(', ');
    })
    .catch(err => summary.textContent = 'Network error: ' + err);
  }
});
