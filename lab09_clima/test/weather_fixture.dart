Map<String, dynamic> weatherJson({
  String city = 'Hanoi',
  String country = 'VN',
  int condition = 801,
}) => {
  'name': city,
  'sys': {'country': country},
  'main': <String, dynamic>{
    'temp': 22,
    'feels_like': 22.6,
    'humidity': 80,
    'temp_min': 20.5,
    'temp_max': 23,
  },
  'wind': {'speed': 2.8},
  'weather': [
    {'description': 'few clouds', 'id': condition, 'icon': '02d'},
  ],
  'timezone': 25200,
  'dt': 1767225600,
};
