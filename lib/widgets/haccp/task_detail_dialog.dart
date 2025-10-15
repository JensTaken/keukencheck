import 'package:flutter/material.dart';
import 'package:keukencheck/classes/task.dart';

class TaskDetailDialog extends StatefulWidget {
  final Task task;
  final String? selectedEmployee;
  final Function(Task) onTaskUpdated;

  const TaskDetailDialog({
    super.key,
    required this.task,
    required this.selectedEmployee,
    required this.onTaskUpdated,
  });

  @override
  State<TaskDetailDialog> createState() => _TaskDetailDialogState();
}

class _TaskDetailDialogState extends State<TaskDetailDialog> {
  late Task _currentTask;
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
    _initializeControllers();
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _initializeControllers() {
    if (_isTerugkoelenTask()) {
      print("Initializing controllers for Terugkoelen task");
      _controllers['productNaam'] = TextEditingController(text: _currentTask.data['productNaam'] ?? '');
      _controllers['startTime'] = TextEditingController(text: _currentTask.data['startTime'] ?? '');
      _controllers['tempStart'] = TextEditingController(text: _currentTask.data['tempStart']?.toString() ?? '');
      _controllers['temp2u'] = TextEditingController(text: _currentTask.data['temp2u']?.toString() ?? '');
      _controllers['temp5u'] = TextEditingController(text: _currentTask.data['temp5u']?.toString() ?? '');
    } else if (_isOntvangstTask()) {
      print("Initializing controllers for Ontvangst task");
      _controllers['tempKoelwaren'] = TextEditingController(text: _currentTask.data['tempKoelwaren']?.toString() ?? '');
      _controllers['tempVrieswaren'] = TextEditingController(text: _currentTask.data['tempVrieswaren']?.toString() ?? '');
    } else if (_isFridgeTempsTask()) {
      for (int i = 1; i <= 3; i++) {
        _controllers['fridge$i'] = TextEditingController(text: _currentTask.data['fridge$i']?.toString() ?? '');
      }
      for (int i = 1; i <= 2; i++) {
        _controllers['freezer$i'] = TextEditingController(text: _currentTask.data['freezer$i']?.toString() ?? '');
      }
    }
  }

  bool _isTerugkoelenTask() {
    return _currentTask.title.toLowerCase() == "terugkoelen";
  }

  bool _isOntvangstTask() {
    return _currentTask.title.toLowerCase().contains('ontvangst') && 
           (_currentTask.title.toLowerCase().contains('vrieswaren') || 
            _currentTask.title.toLowerCase().contains('koelwaren') || 
            _currentTask.title.toLowerCase().contains('droogwaren'));
  }

  bool _isFridgeTempsTask() {
    return _currentTask.title == "Temperatuur koelingen controleren";
  }

  Widget _buildTerugkoelenForm() {
    return Column(
      children: [
        _buildTextField('Product Naam', 'productNaam', isRequired: true),
        const SizedBox(height: 16),
        _buildTimeField('Start Tijd', 'startTime'),
        const SizedBox(height: 16),
        Text(
          'Temperaturen (°C)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _buildTemperatureField('Temperatuur bij start', 'tempStart'),
        const SizedBox(height: 8),
        _buildTemperatureField('Temperatuur na 2 uur', 'temp2u'),
        const SizedBox(height: 8),
        _buildTemperatureField('Temperatuur na 5 uur', 'temp5u'),
      ],
    );
  }

  Widget _buildOntvangstForm() {
    return Column(
      children: [
        Text(
          'Temperaturen bij ontvangst (°C)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildTemperatureField('Temperatuur Koelwaren', 'tempKoelwaren'),
        const SizedBox(height: 16),
        _buildTemperatureField('Temperatuur Vrieswaren', 'tempVrieswaren'),
      ],
    );
  }

  Widget _buildFridgeTempsForm() {
    return Column(
      children: [
        Text(
          'Koelkasten (°C)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue[700]),
        ),
        const SizedBox(height: 8),
        ...List.generate(3, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildTemperatureField('Koelkast ${index + 1}', 'fridge${index + 1}'),
          );
        }),
        const SizedBox(height: 16),
        Text(
          'Vriezers (°C)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.purple[700]),
        ),
        const SizedBox(height: 8),
        ...List.generate(2, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildTemperatureField('Vriezer ${index + 1}', 'freezer${index + 1}'),
          );
        }),
      ],
    );
  }

  Widget _buildTextField(String label, String key, {bool isRequired = false}) {
    return TextFormField(
      controller: _controllers[key],
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildTimeField(String label, String key) {
    return TextFormField(
      controller: _controllers[key],
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        suffixIcon: IconButton(
          icon: Icon(Icons.access_time),
          onPressed: () async {
            final TimeOfDay? time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
            );
            if (time != null) {
              _controllers[key]?.text = time.format(context);
            }
          },
        ),
      ),
      readOnly: true,
    );
  }

  Widget _buildTemperatureField(String label, String key) {
    return TextFormField(
      controller: _controllers[key],
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        suffixText: '°C',
      ),
    );
  }

  bool _validateForm() {
    if (widget.selectedEmployee == null || widget.selectedEmployee!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecteer eerst een medewerker')),
      );
      return false;
    }

    if (_isTerugkoelenTask()) {
      if (_controllers['productNaam']?.text.isEmpty == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product naam is verplicht')),
        );
        return false;
      }
    }

    return true;
  }

  void _saveTask() {
    if (!_validateForm()) return;

    final updatedData = Map<String, dynamic>.from(_currentTask.data);
    
    // Save all controller values
    for (var entry in _controllers.entries) {
      final value = entry.value.text.trim();
      if (value.isNotEmpty) {
        // Try to parse as number for temperature fields
        if (entry.key.startsWith('temp') || entry.key.startsWith('fridge') || entry.key.startsWith('freezer')) {
          updatedData[entry.key] = double.tryParse(value) ?? value;
        } else {
          updatedData[entry.key] = value;
        }
      }
    }

    final updatedTask = _currentTask.copyWith(
      completed: true,
      medewerker: widget.selectedEmployee ?? '',
      data: updatedData,
    );

    widget.onTaskUpdated(updatedTask);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    _currentTask.title,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _currentTask.description,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),

            // Form content
            Expanded(
              child: SingleChildScrollView(
                child: _isTerugkoelenTask()
                    ? _buildTerugkoelenForm()
                    : _isOntvangstTask()
                        ? _buildOntvangstForm()
                        : _isFridgeTempsTask()
                            ? _buildFridgeTempsForm()
                            : Container(
                                child: Text('Geen extra velden nodig voor deze taak'),
                              ),
              ),
            ),

            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Annuleren'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Voltooien'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
