// Change this value to switch environments
const String environment = 'dev';

Map<String, String> apiBaseUrls = {
  'dev': 'http://192.168.1.10:1337',
  'prod': 'https://goodact-vcm3.onrender.com'
};

String get appName => "Planwise";

String get baseUrl => apiBaseUrls[environment]!;
String get bearerToken => "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1aWQiOiI2N2UyMjJhN2UzMzU0NDE1NjU5ZjcyY2YiLCJpYXQiOjE3NDUxODYyNTIsImV4cCI6MTgzMTU4NjI1Mn0.viIcwfFtyzurkXOoJhUKogBaydHHAfpOiR99c7OTgHU";