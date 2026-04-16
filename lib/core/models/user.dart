import 'dart:io';
import 'package:flutter/foundation.dart';

class User {
  String email;
  String name;
  String lastName;
  String age;
  String gender;
  String? address;  // Changed from GeoPoint? to String?
  String userID;
  String image_url;
  String appIdentifier;
  bool isVolunteer;
  bool isAvailable;
  String? location;  // Changed from GeoPoint? to String?
  List<String> assignedTasks;
  double rating;
  String feedback;
  String? current_location;  // Changed from GeoPoint? to String?

  User({
    this.email = '',
    this.name = '',
    this.lastName = '',
    this.age = '',
    this.gender = '',
    this.address,
    this.userID = '',
    this.image_url = '',
    this.isVolunteer = false,
    this.isAvailable = true,
    this.location,
    this.assignedTasks = const [],
    this.rating = 0.0,
    this.feedback = 'Negative',
    this.current_location,
  }) : appIdentifier = 'GoGreen ${kIsWeb ? 'Web' : Platform.operatingSystem}';

  String fullName() => '$name $lastName';

  factory User.fromJson(Map<String, dynamic> parsedJson) {
    return User(
      email: parsedJson['email'] ?? '',
      name: parsedJson['name'] ?? '',
      lastName: parsedJson['lastName'] ?? '',
      age: parsedJson['age'] ?? '',
      gender: parsedJson['gender'] ?? '',
      address: parsedJson['address'] as String?,
      userID: parsedJson['id'] ?? parsedJson['userID'] ?? '',
      image_url: parsedJson['image_url'] ?? '',
      isVolunteer: parsedJson['isVolunteer'] ?? false,
      isAvailable: parsedJson['isAvailable'] ?? true,
      location: parsedJson['location'] as String?,
      assignedTasks: List<String>.from(parsedJson['assignedTasks'] ?? []),
      rating: (parsedJson['rating'] ?? 0.0).toDouble(),
      feedback: parsedJson['feedback'] ?? '',
      current_location: parsedJson['current_location'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'name': name,
      'lastName': lastName,
      'age': age,
      'gender': gender,
      'address': address,
      'id': userID,
      'image_url': image_url,
      'appIdentifier': appIdentifier,
      'isVolunteer': isVolunteer,
      'isAvailable': isAvailable,
      'location': location,
      'assignedTasks': assignedTasks,
      'rating': rating,
      'feedback': feedback,
      'current_location': current_location,
    };
  }

  User copyWith({
    String? email,
    String? name,
    String? lastName,
    String? age,
    String? gender,
    String? address,
    String? userID,
    String? image_url,
    bool? isVolunteer,
    bool? isAvailable,
    String? location,
    List<String>? assignedTasks,
    double? rating,
    String? feedback,
    String? current_location,
  }) {
    return User(
      email: email ?? this.email,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      userID: userID ?? this.userID,
      image_url: image_url ?? this.image_url,
      isVolunteer: isVolunteer ?? this.isVolunteer,
      isAvailable: isAvailable ?? this.isAvailable,
      location: location ?? this.location,
      assignedTasks: assignedTasks ?? this.assignedTasks,
      rating: rating ?? this.rating,
      feedback: feedback ?? this.feedback,
      current_location: current_location ?? this.current_location,
    );
  }
}