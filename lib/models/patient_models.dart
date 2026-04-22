class Schedule {
  final int id;
  final String time;
  final String frequency;
  final String startDate;
  final String? endDate;
  final bool isActive;

  Schedule({
    required this.id,
    required this.time,
    required this.frequency,
    required this.startDate,
    this.endDate,
    required this.isActive,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      time: json['time']?.toString() ?? '',
      frequency: json['frequency']?.toString() ?? 'daily',
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString(),
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'frequency': frequency,
      'start_date': startDate,
      'end_date': endDate,
      'is_active': isActive,
    };
  }
}

class Medicine {
  final int id;
  final String medicineName;
  final String dosage;
  final String notes;
  final List<Schedule> schedules;

  Medicine({
    required this.id,
    required this.medicineName,
    required this.dosage,
    required this.notes,
    required this.schedules,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    var schedulesList = json['schedules'] as List? ?? [];
    List<Schedule> schedules = schedulesList.map((i) => Schedule.fromJson(i)).toList();
    return Medicine(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      medicineName: json['medicine_name']?.toString() ?? '',
      dosage: json['dosage']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      schedules: schedules,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medicine_name': medicineName,
      'dosage': dosage,
      'notes': notes,
    };
  }
}

class Patient {
  final int id;
  final String name;
  final String relationship;
  final int age;
  final String? phoneNumber;
  final String? conditions;
  final List<Medicine> medicines;

  Patient({
    required this.id,
    required this.name,
    required this.relationship,
    required this.age,
    this.phoneNumber,
    this.conditions,
    required this.medicines,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    var medsList = json['medicines'] as List? ?? [];
    List<Medicine> medicines = medsList.map((i) => Medicine.fromJson(i)).toList();
    return Patient(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      relationship: json['relationship']?.toString() ?? '',
      age: json['age'] is int ? json['age'] : int.tryParse(json['age']?.toString() ?? '0') ?? 0,
      phoneNumber: json['phone_number']?.toString(),
      conditions: json['conditions']?.toString(),
      medicines: medicines,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'relationship': relationship,
      'age': age,
      'phone_number': phoneNumber,
      'conditions': conditions,
    };
  }
}
