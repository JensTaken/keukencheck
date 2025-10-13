class Task {
  final String title;
  final String description;
  final List<int> weekdays;
  final Map<String, dynamic> data;
  final bool completed;
  final String medewerker;
  //data should have for example cooling data, eg:
  //**
  // {
  // "terugkoelen" : {"2u": 24.0, etc},
  // "fridgetemps" : {"fridge1": null, "fridge2": null, etc}
  //
  // */
  Task({
    required this.weekdays,
    required this.title,
    required this.description,
    required this.completed,
    required this.medewerker,
    required this.data
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      weekdays: json["weekdays"],
      title: json["title"] ?? "",
      description: json["description"] ?? "",
      completed: json["completed"] ?? false,
      medewerker: json["medewerker"] ?? "",
      data: json["data"] ?? {},
    );
  }

  static Map<String, dynamic> toJson(Task task) {
    return {
      "title": task.title,
      "description": task.description,
      "weekdays": task.weekdays,
      "completed": task.completed,
      "medewerker": task.medewerker,
      "data": task.data,
    };
  }

  Task copyWith({
    String? title,
    String? description,
    List<int>? weekdays,
    Map<String, dynamic>? data,
    bool? completed,
    String? medewerker,
  }) {
    return Task(
      title: title ?? this.title,
      description: description ?? this.description,
      weekdays: weekdays ?? this.weekdays,
      data: data ?? this.data,
      completed: completed ?? this.completed,
      medewerker: medewerker ?? this.medewerker,
    );
  }
}



