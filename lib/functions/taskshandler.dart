import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:keukencheck/classes/task.dart';
import 'package:keukencheck/classes/taskwithcompleted.dart';
import 'package:keukencheck/functions/fetchers.dart';


final String productid = "keukencheck-732e2";
final String apiKey = "AIzaSyAPDhGrzdD4Ztetk-k0dQofpgRDrbQpSVU";





Map<String, dynamic> _convertFirestoreDataToTask(Map<String, dynamic> firestoreData) {
  final taskData = <String, dynamic>{};
  
  for (final entry in firestoreData.entries) {
    final key = entry.key;
    final value = entry.value;
    
    if (value is Map<String, dynamic>) {
      if (value.containsKey('nullValue')) {
        taskData[key] = null;
      } else if (value.containsKey('stringValue')) {
        taskData[key] = value['stringValue'];
      } else if (value.containsKey('integerValue')) {
        taskData[key] = int.tryParse(value['integerValue'].toString()) ?? 0;
      } else if (value.containsKey('doubleValue')) {
        taskData[key] = value['doubleValue'];
      } else if (value.containsKey('booleanValue')) {
        taskData[key] = value['booleanValue'];
      } else if (value.containsKey('mapValue')) {
        
        final nestedFields = value['mapValue']['fields'] as Map<String, dynamic>? ?? {};
        taskData[key] = _convertFirestoreDataToTask(nestedFields);
      } else if (value.containsKey('arrayValue')) {
        
        final arrayValues = value['arrayValue']['values'] as List<dynamic>? ?? [];
        taskData[key] = arrayValues.map((item) {
          if (item is Map<String, dynamic>) {
            if (item.containsKey('stringValue')) return item['stringValue'];
            if (item.containsKey('integerValue')) return int.tryParse(item['integerValue'].toString()) ?? 0;
            if (item.containsKey('doubleValue')) return item['doubleValue'];
            if (item.containsKey('booleanValue')) return item['booleanValue'];
            if (item.containsKey('mapValue')) {
              final nestedFields = item['mapValue']['fields'] as Map<String, dynamic>? ?? {};
              return _convertFirestoreDataToTask(nestedFields);
            }
          }
          return item;
        }).toList();
      }
    }
  }
  
  return taskData;
}

Map<String, dynamic> _convertTaskDataToFirestore(Map<String, dynamic> data) {
  final firestoreData = <String, dynamic>{};
  
  for (final entry in data.entries) {
    final key = entry.key;
    final value = entry.value;
    
    if (value == null) {
      firestoreData[key] = {"nullValue": null};
    } else if (value is String) {
      firestoreData[key] = {"stringValue": value};
    } else if (value is int) {
      firestoreData[key] = {"integerValue": value.toString()};
    } else if (value is double) {
      firestoreData[key] = {"doubleValue": value};
    } else if (value is bool) {
      firestoreData[key] = {"booleanValue": value};
    } else if (value is Map<String, dynamic>) {
      
      firestoreData[key] = {
        "mapValue": {
          "fields": _convertTaskDataToFirestore(value)
        }
      };
    } else if (value is List) {
      
      firestoreData[key] = {
        "arrayValue": {
          "values": value.map((item) {
            if (item is String) return {"stringValue": item};
            if (item is int) return {"integerValue": item.toString()};
            if (item is double) return {"doubleValue": item};
            if (item is bool) return {"booleanValue": item};
            if (item is Map<String, dynamic>) {
              return {
                "mapValue": {
                  "fields": _convertTaskDataToFirestore(item)
                }
              };
            }
            return {"stringValue": item.toString()};
          }).toList()
        }
      };
    } else {
      
      firestoreData[key] = {"stringValue": value.toString()};
    }
  }
  
  return firestoreData;
}

Future<void> saveAllCompletedTasks(DateTime currentDate, List<Task> filteredTasks, BuildContext context) async {
    try {
      final dateStr = "${currentDate.day.toString().padLeft(2, '0')}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.year}";
      
      
      final completedTasks = filteredTasks.where((task) => task.completed).toList();
      
      
      final docId = "${currentDate.day.toString().padLeft(2, '0')}_${currentDate.month.toString().padLeft(2, '0')}_${currentDate.year}";
      print(docId);
      final String endpoint = "https://firestore.googleapis.com/v1/projects/$productid/databases/(default)/documents/v1/tasks/completed/$docId?key=$apiKey";

      
      bool? existingOpenStatus;
      try {
        final getResponse = await http.get(Uri.parse(endpoint));
        if (getResponse.statusCode == 200) {
          final Map<String, dynamic> existingData = json.decode(getResponse.body);
          if (existingData.containsKey('fields') && existingData['fields'] != null) {
            final fields = existingData['fields'] as Map<String, dynamic>;
            if (fields.containsKey('open') && fields['open'] != null) {
              existingOpenStatus = fields['open']['booleanValue'] as bool?;
            }
          }
        }
      } catch (e) {
        print("Could not fetch existing document to preserve open status: $e");
      }

      
      final Map<String, dynamic> allTasksData = {
        "fields": {
          "date": {"stringValue": dateStr},
          "completedTasks": {
            "arrayValue": {
              "values": completedTasks.map((task) => {
                "mapValue": {
                  "fields": {
                    "title": {"stringValue": task.title},
                    "description": {"stringValue": task.description},
                    "medewerker": {"stringValue": task.medewerker},
                    "completedAt": {"stringValue": task.data["completedAt"] ?? ""},
                    "weekdays": {
                      "arrayValue": {
                        "values": task.weekdays.map((day) => {"integerValue": day.toString()}).toList()
                      }
                    },
                    "data": {
                      "mapValue": {
                        "fields": _convertTaskDataToFirestore(task.data)
                      }
                    }
                  }
                }
              }).toList()
            }
          }
        }
      };

      
      if (existingOpenStatus != null) {
        allTasksData["fields"]["open"] = {"booleanValue": existingOpenStatus};
      }

      
       var response = await http.patch(
          Uri.parse(endpoint),
          headers: {
            'Content-Type': 'application/json',
          },
          body: json.encode(allTasksData),
        );
    

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ All completed tasks saved successfully to database");
      }
    } catch (e) {
      if(!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fout bij opslaan van taken. Probeer het opnieuw.'),
          backgroundColor: Colors.red,
        ),
      );

    }
  }


Future<List<Task>> fetchCompletedTasks(DateTime date) async {
  try {
    
    final docId = "${date.day.toString().padLeft(2, '0')}_${date.month.toString().padLeft(2, '0')}_${date.year}";
    final String endpoint = "https://firestore.googleapis.com/v1/projects/$productid/databases/(default)/documents/v1/tasks/completed/$docId?key=$apiKey";

    final response = await http.get(Uri.parse(endpoint));
    
    if (response.statusCode != 200) {
      print("No completed tasks found for date: $docId");
      return <Task>[];
    }

    final Map<String, dynamic> data = json.decode(response.body);
    
    if (!data.containsKey('fields') || data['fields'] == null) {
      return <Task>[];
    }

    final fields = data['fields'] as Map<String, dynamic>;
    if (!fields.containsKey('completedTasks') || fields['completedTasks'] == null || fields['completedTasks']['arrayValue']['values'] == null) {
      print("No completed tasks found for date: $docId");
      return <Task>[];
    }

    final tasksArray = fields['completedTasks']['arrayValue']['values'] as List<dynamic>;
    return tasksArray
        .map((e) => _safeCreateTaskFromCompleted(e['mapValue']['fields'] as Map<String, dynamic>))
        .where((task) => task != null)
        .cast<Task>()
        .toList();
  } catch (e) {
    print("Error fetching completed tasks: $e");
    return <Task>[];
  }
}

Future<TasksWithDayStatus> loadTasksWithCompletedStatus(List<Task> allTasks, DateTime date) async {
  try {
    
    final currentWeekday = date.weekday;
    final dayTasks = allTasks.where((task) {
      return task.weekdays.contains(currentWeekday);
    }).toList();

    
    final futures = await Future.wait([
      fetchCompletedTasks(date),
      fetchDayOpenCloseStatus(date),
    ]);
    
    final completedTasks = futures[0] as List<Task>;
    final isDayOpen = futures[1] as bool;
    
    
    final completedTaskTitles = <String>{};
    final completedTasksMap = <String, Task>{};
    
    for (final completedTask in completedTasks) {
      completedTaskTitles.add(completedTask.title);
      completedTasksMap[completedTask.title] = completedTask;
    }

    
    final mergedTasks = dayTasks.map((task) {
      if (completedTaskTitles.contains(task.title)) {
        final completedTask = completedTasksMap[task.title]!;
        return task.copyWith(
          completed: true,
          medewerker: completedTask.medewerker,
          data: {...task.data, ...completedTask.data},
        );
      }
      return task;
    }).toList();

    return TasksWithDayStatus(tasks: mergedTasks, isDayOpen: isDayOpen);
  } catch (e) {
    print("Error loading tasks with completed status: $e");
    final currentWeekday = date.weekday;
    final fallbackTasks = allTasks.where((task) {
      return task.weekdays.contains(currentWeekday);
    }).toList();
    return TasksWithDayStatus(tasks: fallbackTasks, isDayOpen: true); 
  }
}

Task? _safeCreateTaskFromCompleted(Map<String, dynamic> json) {
  try {
    final titleField = json['title']?['stringValue'];
    final descriptionField = json['description']?['stringValue'];
    final medewerkerField = json['medewerker']?['stringValue'];
    final completedAtField = json['completedAt']?['stringValue'];
    final weekdaysField = json['weekdays']?['arrayValue']?['values'];

    if (titleField == null || descriptionField == null || weekdaysField == null) {
      return null;
    }

    final title = titleField as String;
    final description = descriptionField as String;
    final medewerker = medewerkerField as String? ?? '';
    final completedAt = completedAtField as String? ?? '';
    final weekdaysJson = weekdaysField as List<dynamic>;

    if (title.trim().isEmpty || weekdaysJson.isEmpty) {
      return null;
    }

    final weekdays = <int>[];
    for (final dayItem in weekdaysJson) {
      final dayValue = dayItem['integerValue'];
      if (dayValue != null) {
        final day = int.tryParse(dayValue.toString());
        if (day != null && day >= 1 && day <= 7) {
          weekdays.add(day);
        }
      }
    }

    if (weekdays.isEmpty) {
      return null;
    }
    
    final dataField = json['data']?['mapValue']?['fields'];
    final data = <String, dynamic>{
      'completedAt': completedAt,
    };
    
    
    if (dataField != null) {
      final savedData = _convertFirestoreDataToTask(dataField as Map<String, dynamic>);
      data.addAll(savedData);
    }

    return Task(
      title: title.trim(),
      description: description.trim(),
      weekdays: weekdays,
      completed: true, 
      medewerker: medewerker,
      data: data,
    );
  } catch (e) {
    print("Error creating task from completed data: $e");
    return null;
  }
}


Future<bool> fetchDayOpenCloseStatus(DateTime day) async {
  try {
    
    final docId = "${day.day.toString().padLeft(2, '0')}_${day.month.toString().padLeft(2, '0')}_${day.year}";
    final String endpoint = "https://firestore.googleapis.com/v1/projects/$productid/databases/(default)/documents/v1/tasks/completed/$docId?key=$apiKey";

    final response = await http.get(Uri.parse(endpoint));
    
    if (response.statusCode == 200) {
      
      final Map<String, dynamic> data = json.decode(response.body);
      if (data.containsKey('fields') && data['fields'] != null) {
        final fields = data['fields'] as Map<String, dynamic>;
        if (fields.containsKey('open') && fields['open'] != null) {
          return fields['open']['booleanValue'] as bool? ?? true; 
        }
      }
    }
    
    
    return true;
  } catch (e) {
    print("Error fetching day open/close status: $e");
    return true; 
  }
}

Future<bool> switchOpenClose(DateTime day) async {
  try {
    
    final docId = "${day.day.toString().padLeft(2, '0')}_${day.month.toString().padLeft(2, '0')}_${day.year}";
    final String endpoint = "https://firestore.googleapis.com/v1/projects/$productid/databases/(default)/documents/v1/tasks/completed/$docId?key=$apiKey";
    final response = await http.get(Uri.parse(endpoint));
    
    bool currentOpenStatus = true; 
    Map<String, dynamic>? existingFields;
    
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      if (data.containsKey('fields') && data['fields'] != null) {
        existingFields = data['fields'] as Map<String, dynamic>;
        if (existingFields.containsKey('open') && existingFields['open'] != null) {
          currentOpenStatus = existingFields['open']['booleanValue'] as bool? ?? true;
        }
      }
    }
  
    final newOpenStatus = !currentOpenStatus;
    
    
    final Map<String, dynamic> updateData = {
      "fields": {}
    };
    
    
    if (existingFields != null) {
      updateData["fields"] = Map<String, dynamic>.from(existingFields);
    } else {
      
      final dateStr = "${day.day.toString().padLeft(2, '0')}-${day.month.toString().padLeft(2, '0')}-${day.year}";
      updateData["fields"]["date"] = {"stringValue": dateStr};
    }
    updateData["fields"]["open"] = {"booleanValue": newOpenStatus};
    final patchResponse = await http.patch(
      Uri.parse(endpoint),
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode(updateData),
    );

    if (patchResponse.statusCode == 200 || patchResponse.statusCode == 201) {
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}

Future<void> resetDayToOpen(DateTime day) async {
  try {
    final docId = "${day.day.toString().padLeft(2, '0')}_${day.month.toString().padLeft(2, '0')}_${day.year}";
    final dateStr = "${day.day.toString().padLeft(2, '0')}-${day.month.toString().padLeft(2, '0')}-${day.year}";
    final String endpoint = "https://firestore.googleapis.com/v1/projects/$productid/databases/(default)/documents/v1/tasks/completed/$docId?key=$apiKey";
    final resetData = {
      "fields": {
        "date": {"stringValue": dateStr},
        "open": {"booleanValue": true},
        "lastUpdated": {"stringValue": DateTime.now().toIso8601String()},
        "completedTasks": {
          "arrayValue": {
            "values": []
          }
        }
      }
    };

    final response = await http.patch(
      Uri.parse(endpoint),
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode(resetData),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      print("✅ Day reset successfully: $docId");
    } else {
      print("❌ Failed to reset day: ${response.statusCode}");
    }
  } catch (e) {
    print("❌ Error resetting day: $e");
  }
}
