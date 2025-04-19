// Change this value to switch environments
const String environment = 'dev';

Map<String, String> apiBaseUrls = {
  'dev': 'http://192.168.57.1:1337',
  'prod': 'https://your-prod-domain.com'
};

String get baseUrl => apiBaseUrls[environment]!;
String get bearerToken => "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1aWQiOiI2N2UyMjJhN2UzMzU0NDE1NjU5ZjcyY2YiLCJpYXQiOjE3NDUwNDU0OTEsImV4cCI6MTgzMTQ0NTQ5MX0.P3mj6LGOlCqXt_7pi_Faz70zkFI_-L0jhwAC1-rgl0Q";