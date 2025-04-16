// Change this value to switch environments
const String environment = 'dev';

Map<String, String> apiBaseUrls = {
  'dev': 'http://192.168.1.10:1337',
  'prod': 'https://your-prod-domain.com'
};

String get baseUrl => apiBaseUrls[environment]!;
String get bearerToken => "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1aWQiOiI2N2UyMjJhN2UzMzU0NDE1NjU5ZjcyY2YiLCJpYXQiOjE3NDQ3OTk4NDcsImV4cCI6MTgzMTE5OTg0N30.jPJCeYDjEE5hK484VSfYDh2CvwA5HnD2vUrEo2o9ksw";