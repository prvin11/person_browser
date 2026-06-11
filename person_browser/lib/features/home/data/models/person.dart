class Person {
  final String name;
  final String email;
  final String gender;
  final String location;
  final String profession;
  final String imageUrl;

  Person({
    required this.name,
    required this.email,
    required this.gender,
    required this.location,
    required this.profession,
    required this.imageUrl,
  });

  factory Person.fromJson(Map<String, dynamic> jsonData) {
    return Person(
      name: jsonData['name'],
      email: jsonData['email'],
      gender: jsonData['gender'],
      location: jsonData['location'],
      profession: jsonData['Role'],
      imageUrl: jsonData['avatar'],
    );
  }
}
