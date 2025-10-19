import 'dart:math';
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
  final Map<String, bool> _checkboxes = {};
  final Map<String, bool> _fieldErrors = {};
  String? _errorMessage;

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
      _controllers['productNaam'] = TextEditingController(text: _currentTask.data['productNaam'] ?? '');
      _controllers['startTime'] = TextEditingController(text: _currentTask.data['startTime'] ?? '');
      _controllers['tempStart'] = TextEditingController(text: _currentTask.data['tempStart']?.toString() ?? '');
      _controllers['temp2u'] = TextEditingController(text: _currentTask.data['temp2u']?.toString() ?? '');
      _controllers['temp5u'] = TextEditingController(text: _currentTask.data['temp5u']?.toString() ?? '');
    } else if (_isOntvangstDroogwarenTask() || _isOntvangstKoelwarenTask() || _isOntvangstVrieswarenTask()) {
      
      _checkboxes['verpakkingIntact'] = _currentTask.data['verpakkingIntact'] ?? false;
      _checkboxes['nietOverDatum'] = _currentTask.data['nietOverDatum'] ?? false;
      _checkboxes['qualityCheck'] = _currentTask.data['qualityCheck'] ?? false;
      _checkboxes['productGestickerd'] = _currentTask.data['productGestickerd'] ?? false;
      
      
      if (_isOntvangstKoelwarenTask() || _isOntvangstVrieswarenTask()) {
        _controllers['tempProduct'] = TextEditingController(text: _currentTask.data['tempProduct']?.toString() ?? '');
      }
    } else if (_isFridgeTempsTask()) {
      for (int i = 1; i <= 3; i++) {
        _controllers['fridge$i'] = TextEditingController(text: _currentTask.data['fridge$i']?.toString() ?? '');
      }
      for (int i = 1; i <= 2; i++) {
        _controllers['freezer$i'] = TextEditingController(text: _currentTask.data['freezer$i']?.toString() ?? '');
      }
    } else if (_isTemperatuurGeregenereerdTask()) {
      _controllers['productNaam'] = TextEditingController(text: _currentTask.data['productNaam'] ?? '');
      _controllers['temperatuur'] = TextEditingController(text: _currentTask.data['temperatuur']?.toString() ?? '');
    }
  }

  bool _isTerugkoelenTask() {
    return _currentTask.title.toLowerCase() == "terugkoelen";
  }

  bool _isOntvangstDroogwarenTask() {
    return _currentTask.title.toLowerCase().contains('ontvangst') &&
           _currentTask.title.toLowerCase().contains('droogwaren');
  }

  bool _isOntvangstKoelwarenTask() {
    return _currentTask.title.toLowerCase().contains('ontvangst') &&
           _currentTask.title.toLowerCase().contains('koelwaren');
  }

  bool _isOntvangstVrieswarenTask() {
    return _currentTask.title.toLowerCase().contains('ontvangst') &&
           _currentTask.title.toLowerCase().contains('vrieswaren');
  }

  bool _isFridgeTempsTask() {
    return _currentTask.title == "Temperatuur koelingen en vriezers controleren";
  }

  bool _isTemperatuurGeregenereerdTask() {
    return _currentTask.title.toLowerCase().contains('temperatuur') && 
           _currentTask.title.toLowerCase().contains('geregenereerd');
  }

  bool _isValidTemperature(String key, double temperature) {
    
    if (key == 'tempProduct' && _isOntvangstKoelwarenTask()) {
      return temperature >= 2.0 && temperature <= 7.0;
    }
    
    
    if (key.startsWith('fridge')) {
      return temperature >= 2.0 && temperature <= 7.0;
    }
    
    
    if (key == 'tempProduct' && _isOntvangstVrieswarenTask()) {
      return temperature >= -22.0 && temperature <= -18.0;
    }
    
    
    if (key.startsWith('freezer')) {
      return temperature >= -22.0 && temperature <= -18.0;
    }
    
    
    return true;
  }

  String _getTemperatureRangeMessage(String key) {
    if ((key == 'tempProduct' && _isOntvangstKoelwarenTask()) || key.startsWith('fridge')) {
      return 'De temperatuur moet eigenlijk tussen 2°C en 7°C zijn. Onderneem actie!';
    }
    if ((key == 'tempProduct' && _isOntvangstVrieswarenTask()) || key.startsWith('freezer')) {
      return 'De temperatuur moet eigenlijk tussen -22°C en -18°C zijn. Onderneem actie!';
    }
    return 'Ongeldige temperatuur. Onderneem actie!';
  }

  void _fillTerugkoelenTestData() {
    final random = Random();
    
    
    final productNames = [
      'Quiche', 'Soep', 'Pepersaus', 'Champsaus', 'Gratin', "Soep vd dag"
    ];
    
    
    _controllers['productNaam']?.text = productNames[random.nextInt(productNames.length)];
    
    
    final startHour = 11 + random.nextInt(4); 
    final startMinute = random.nextInt(60);
    _controllers['startTime']?.text = '${startHour.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')}';
    
    
    final startTemp = 60.0 + random.nextDouble() * 20.0; 
    _controllers['tempStart']?.text = startTemp.toStringAsFixed(1);
    
    
    final temp2h = 30.0 + random.nextDouble() * 20.0; 
    _controllers['temp2u']?.text = temp2h.toStringAsFixed(1);
    
    
    final temp5h = 2.0 + random.nextDouble() * 5.0; 
    _controllers['temp5u']?.text = temp5h.toStringAsFixed(1);
    
    setState(() {
      
      _fieldErrors.clear();
      _errorMessage = null;
    });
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
        Row(
          children: [
            Expanded(child: _buildTemperatureField('Na 2 uur', 'temp2u')),
            const SizedBox(width: 16),
            Expanded(child: _buildTemperatureField('Na 5 uur', 'temp5u')),
          ],
        ),
      ],
    );
  }

  Widget _buildOntvangstDroogwarenForm() {
    return Column(
      children: [
        Text(
          'Controles bij ontvangst droogwaren',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildCheckboxRow('Verpakking intact', 'verpakkingIntact'),
        _buildCheckboxRow('Niet over datum geleverd', 'nietOverDatum'),
        _buildCheckboxRow('Quality check', 'qualityCheck'),
        _buildCheckboxRow('Product correct gestickerd', 'productGestickerd'),
      ],
    );
  }

  Widget _buildOntvangstKoelwarenForm() {
    return Column(
      children: [
        Text(
          'Controles bij ontvangst koelwaren',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildCheckboxRow('Verpakking intact', 'verpakkingIntact'),
        _buildCheckboxRow('Niet over datum geleverd', 'nietOverDatum'),
        _buildCheckboxRow('Quality check', 'qualityCheck'),
        _buildCheckboxRow('Product correct gestickerd', 'productGestickerd'),
        const SizedBox(height: 16),
        _buildTemperatureField('Temperatuur van product', 'tempProduct', isRequired: true),
      ],
    );
  }

  Widget _buildOntvangstVrieswarenForm() {
    return Column(
      children: [
        Text(
          'Controles bij ontvangst vrieswaren',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildCheckboxRow('Verpakking intact', 'verpakkingIntact'),
        _buildCheckboxRow('Niet over datum geleverd', 'nietOverDatum'),
        _buildCheckboxRow('Quality check', 'qualityCheck'),
        _buildCheckboxRow('Product correct gestickerd', 'productGestickerd'),
        const SizedBox(height: 16),
        _buildTemperatureField('Temperatuur van product', 'tempProduct', isRequired: true),
      ],
    );
  }

  Widget _buildFridgeTempsForm() {
    return Column(
      children: [
        Text(
          'Koelkasten (°C)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildTemperatureField('Koelkast 1e hok', 'fridge1')),
            const SizedBox(width: 8),
            Expanded(child: _buildTemperatureField('Werkbank koeling', 'fridge2')),
            const SizedBox(width: 8),
            Expanded(child: _buildTemperatureField('Werkbank vriezer', 'fridge3')),
            const SizedBox(width: 8),
            Expanded(child: _buildTemperatureField('Koelkast beneden', 'fridge4')),
            const SizedBox(width: 8),
            Expanded(child: _buildTemperatureField('Saladiere', 'fridge5')),
            const SizedBox(width: 8),
            Expanded(child: _buildTemperatureField('Koellades', 'fridge6')),
            const SizedBox(width: 8),
            Expanded(child: _buildTemperatureField('Tapkoeling', 'fridge7')),
            const SizedBox(width: 8),
            Expanded(child: _buildTemperatureField('Melkresevoir', 'fridge8')),

          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Vriezers (°C)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildTemperatureField('Brood vriezer', 'freezer1')),
            const SizedBox(width: 16),
            Expanded(child: _buildTemperatureField('Ijs vriezer', 'freezer2')),
            const SizedBox(width: 16),
            Expanded(child: _buildTemperatureField('Ijs vriezer', 'freezer3')),
            const SizedBox(width: 16),
            Expanded(child: _buildTemperatureField('Vriezer beneden', 'freezer4')), 
            const Spacer(), 
          ],
        ),
      ],
    );
  }

  Widget _buildTemperatuurGeregenereerdForm() {
    return Column(
      children: [
        _buildTextField('Product Naam', 'productNaam', isRequired: true),
        const SizedBox(height: 16),
        _buildTemperatureField('Temperatuur', 'temperatuur', isRequired: true),
      ],
    );
  }

  Widget _buildTextField(String label, String key, {bool isRequired = false}) {
    final hasError = _fieldErrors[key] ?? false;
    return TextFormField(
      controller: _controllers[key],
      style: const TextStyle(fontSize: 15),
      onChanged: (value) {
        if (value.trim().isNotEmpty) {
          setState(() {
            _fieldErrors[key] = false; 
            _errorMessage = null; 
          });
        }
      },
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        labelStyle: TextStyle(
          fontSize: 15,
          color: hasError ? Colors.red : null,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: hasError ? Colors.red : Colors.grey,
            width: hasError ? 2 : 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: hasError ? Colors.red : Colors.grey,
            width: hasError ? 2 : 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: hasError ? Colors.red : Colors.grey,
            width: hasError ? 2 : 1,
          ),
        ),
        filled: true,
        fillColor: hasError ? Colors.red[50] : Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  Widget _buildTimeField(String label, String key) {
    final hasError = _fieldErrors[key] ?? false;
    return TextFormField(
      controller: _controllers[key],
      readOnly: true, 
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontSize: 15,
          color: hasError ? Colors.red : null,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: hasError ? Colors.red : Colors.grey,
            width: hasError ? 2 : 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: hasError ? Colors.red : Colors.grey,
            width: hasError ? 2 : 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: hasError ? Colors.red : Colors.grey,
            width: hasError ? 2 : 1,
          ),
        ),
        filled: true,
        fillColor: hasError ? Colors.red[50] : Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        suffixIcon: IconButton(
          icon: Icon(
            Icons.access_time,
            size: 20,
            color: hasError ? Colors.red : null,
          ),
          onPressed: () async {
            final TimeOfDay? time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
            );
            if (time != null) {
              _controllers[key]?.text = time.format(context);
              setState(() {
                _fieldErrors[key] = false; 
                _errorMessage = null; 
              });
            }
          },
        ),
      ),
      onTap: () async {
        final TimeOfDay? time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
        );
        if (time != null) {
          _controllers[key]?.text = time.format(context);
          setState(() {
            _fieldErrors[key] = false; 
            _errorMessage = null; 
          });
        }
      },
    );
  }

  Widget _buildTemperatureField(String label, String key, {bool isRequired = false}) {
    final hasError = _fieldErrors[key] ?? false;
    return TextFormField(
      controller: _controllers[key],
      readOnly: true, 
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        labelStyle: TextStyle(
          fontSize: 15,
          color: hasError ? Colors.red : null,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: hasError ? Colors.red : Colors.grey,
            width: hasError ? 2 : 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: hasError ? Colors.red : Colors.grey,
            width: hasError ? 2 : 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: hasError ? Colors.red : Colors.grey,
            width: hasError ? 2 : 1,
          ),
        ),
        filled: true,
        fillColor: hasError ? Colors.red[50] : Colors.grey[50],
        suffixText: '°C',
        suffixStyle: TextStyle(
          fontSize: 14,
          color: hasError ? Colors.red : null,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      onTap: () => _showNumpad(key), 
    );
  }

  Widget _buildCheckboxRow(String label, String key) {
    final hasError = _fieldErrors[key] ?? false;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        border: hasError ? Border.all(color: Colors.red, width: 2) : null,
        borderRadius: BorderRadius.circular(8),
        color: hasError ? Colors.red[50] : null,
      ),
      child: Row(
        children: [
          Checkbox(
            value: _checkboxes[key] ?? false,
            activeColor: hasError ? Colors.red : null,
            onChanged: (value) {
              setState(() {
                _checkboxes[key] = value ?? false;
                if (value == true) {
                  _fieldErrors[key] = false; 
                  _errorMessage = null; 
                }
              });
            },
          ),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                color: hasError ? Colors.red[700] : null,
                fontWeight: hasError ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showNumpad(String key) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _NumpadDialog(
          initialValue: _controllers[key]?.text ?? '',
          onValueChanged: (value) {
            _controllers[key]?.text = value;
            
            
            if (value.isNotEmpty) {
              final temperature = double.tryParse(value);
              if (temperature != null && !_isValidTemperature(key, temperature)) {
                setState(() {
                  _errorMessage = _getTemperatureRangeMessage(key);
                });
              } else {
                setState(() {
                  _errorMessage = null;
                });
              }
            }
            
            setState(() {
              _fieldErrors[key] = false;
            });
          },
        );
      },
    );
  }

  bool _validateForm() {
    
    _fieldErrors.clear();
    List<String> missingFields = [];

    if (widget.selectedEmployee == null || widget.selectedEmployee!.isEmpty) {
      setState(() {
        _errorMessage = 'Selecteer eerst een medewerker';
      });
      return false;
    }

    if (_isTerugkoelenTask()) {
      
      if (_controllers['productNaam']?.text.trim().isEmpty == true) {
        _fieldErrors['productNaam'] = true;
        missingFields.add('Product naam');
      }
      if (_controllers['startTime']?.text.trim().isEmpty == true) {
        _fieldErrors['startTime'] = true;
        missingFields.add('Start tijd');
      }
      
      if (_controllers['tempStart']?.text.trim().isEmpty == true) {
        _fieldErrors['tempStart'] = true;
        missingFields.add('Temperatuur bij start');
      }
      if (_controllers['temp2u']?.text.trim().isEmpty == true) {
        _fieldErrors['temp2u'] = true;
        missingFields.add('Temperatuur na 2 uur');
      }
      if (_controllers['temp5u']?.text.trim().isEmpty == true) {
        _fieldErrors['temp5u'] = true;
        missingFields.add('Temperatuur na 5 uur');
      }
    }

    if (_isTemperatuurGeregenereerdTask()) {
      if (_controllers['productNaam']?.text.trim().isEmpty == true) {
        _fieldErrors['productNaam'] = true;
        missingFields.add('Product naam');
      }
      if (_controllers['temperatuur']?.text.trim().isEmpty == true) {
        _fieldErrors['temperatuur'] = true;
        missingFields.add('Temperatuur');
      }
    }

    if (_isOntvangstDroogwarenTask() || _isOntvangstKoelwarenTask() || _isOntvangstVrieswarenTask()) {
      
      final requiredChecks = ['verpakkingIntact', 'nietOverDatum', 'qualityCheck', 'productGestickerd'];
      for (String check in requiredChecks) {
        if (_checkboxes[check] != true) {
          _fieldErrors[check] = true;
          switch(check) {
            case 'verpakkingIntact':
              missingFields.add('Verpakking intact');
              break;
            case 'nietOverDatum':
              missingFields.add('Niet over datum geleverd');
              break;
            case 'qualityCheck':
              missingFields.add('Quality check');
              break;
            case 'productGestickerd':
              missingFields.add('Product correct gestickerd');
              break;
          }
        }
      }

      
      if ((_isOntvangstKoelwarenTask() || _isOntvangstVrieswarenTask()) && 
          _controllers['tempProduct']?.text.trim().isEmpty == true) {
        _fieldErrors['tempProduct'] = true;
        missingFields.add('Temperatuur van product');
      }
    }

    if (_isFridgeTempsTask()) {
      
      for (int i = 1; i <= 3; i++) {
        if (_controllers['fridge$i']?.text.trim().isEmpty == true) {
          _fieldErrors['fridge$i'] = true;
          missingFields.add('Koelkast $i temperatuur');
        }
      }
      
      for (int i = 1; i <= 2; i++) {
        if (_controllers['freezer$i']?.text.trim().isEmpty == true) {
          _fieldErrors['freezer$i'] = true;
          missingFields.add('Vriezer $i temperatuur');
        }
      }
    }

    if (missingFields.isNotEmpty) {
      setState(() {
        _errorMessage = 'Vul alle verplichte velden in (scroll evt naar beneden): ${missingFields.join(', ')}';
      }); 
      return false;
    }

    
    setState(() {
      _errorMessage = null;
    });
    return true;
  }

  void _saveTask() {
    if (!_validateForm()) return;

    final updatedData = Map<String, dynamic>.from(_currentTask.data);
    
    
    for (var entry in _controllers.entries) {
      final value = entry.value.text.trim();
      if (value.isNotEmpty) {
        
        if (entry.key.startsWith('temp') || entry.key.startsWith('fridge') || entry.key.startsWith('freezer')) {
          updatedData[entry.key] = double.tryParse(value) ?? value;
        } else {
          updatedData[entry.key] = value;
        }
      }
    }

    
    for (var entry in _checkboxes.entries) {
      updatedData[entry.key] = entry.value;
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
            
            Row(
              children: [
                Expanded(
                  child: Text(
                    _currentTask.title,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                
                if (_isTerugkoelenTask())
                  IconButton(
                    onPressed: _fillTerugkoelenTestData,
                    icon: Icon(Icons.science, color: Colors.orange),
                    tooltip: 'Vul testdata in',
                  ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _currentTask.description.replaceAll(r"\n", "\n"),
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
            const SizedBox(height: 24),

            Expanded(
              child: SingleChildScrollView(
                child: _isTerugkoelenTask()
                    ? _buildTerugkoelenForm()
                    : _isOntvangstDroogwarenTask()
                        ? _buildOntvangstDroogwarenForm()
                        : _isOntvangstKoelwarenTask()
                            ? _buildOntvangstKoelwarenForm()
                            : _isOntvangstVrieswarenTask()
                                ? _buildOntvangstVrieswarenForm()
                                : _isFridgeTempsTask()
                                    ? _buildFridgeTempsForm()
                                    : _isTemperatuurGeregenereerdTask()
                                        ? _buildTemperatuurGeregenereerdForm()
                                        : Container(
                                            child: Text('Geen extra velden nodig voor deze taak'),
                                          ),
              ),
            ),

            
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _errorMessage!.contains('temperatuur') ? Colors.orange[50] : Colors.red[50],
                  border: Border.all(
                    color: _errorMessage!.contains('temperatuur') ? Colors.orange : Colors.red, 
                    width: 1
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      _errorMessage!.contains('temperatuur') ? Icons.warning_outlined : Icons.error_outline,
                      color: _errorMessage!.contains('temperatuur') ? Colors.orange : Colors.red,
                      size: 20
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: _errorMessage!.contains('temperatuur') ? Colors.orange[700] : Colors.red[700],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),
            SizedBox(
              height: 40,
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text('Annuleren'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveTask,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: Text('Voltooien'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumpadDialog extends StatefulWidget {
  final String initialValue;
  final Function(String) onValueChanged;

  const _NumpadDialog({
    required this.initialValue,
    required this.onValueChanged,
  });

  @override
  State<_NumpadDialog> createState() => _NumpadDialogState();
}

class _NumpadDialogState extends State<_NumpadDialog> {
  late String _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.initialValue;
  }

  void _onNumberPressed(String number) {
    setState(() {
      if (_currentValue == '0' && number != '.') {
        _currentValue = number;
      } else {
        _currentValue += number;
      }
    });
  }

  void _onOperatorPressed(String operator) {
    setState(() {
      if (operator == '-') {
        
        if (_currentValue.startsWith('-')) {
          _currentValue = _currentValue.substring(1);
        } else if (_currentValue.isNotEmpty && _currentValue != '0') {
          _currentValue = '-$_currentValue';
        } else {
          _currentValue = '-';
        }
      } else if (operator == '.' && !_currentValue.contains('.')) {
        if (_currentValue.isEmpty || _currentValue == '-') {
          _currentValue += '0.';
        } else {
          _currentValue += '.';
        }
      }
    });
  }

  void _onBackspace() {
    setState(() {
      if (_currentValue.isNotEmpty) {
        _currentValue = _currentValue.substring(0, _currentValue.length - 1);
      }
    });
  }

  void _onClear() {
    setState(() {
      _currentValue = '';
    });
  }

  void _onConfirm() {
    widget.onValueChanged(_currentValue);
    Navigator.of(context).pop();
  }

  Widget _buildNumpadButton(String text, VoidCallback onPressed) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            
            Text(
              'Voer temperatuur in',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _currentValue.isEmpty ? '0°C' : '$_currentValue°C',
                style: const TextStyle(fontSize: 20),
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(height: 16),
            
            
            Column(
              children: [
                
                Row(
                  children: [
                    _buildNumpadButton('7', () => _onNumberPressed('7')),
                    _buildNumpadButton('8', () => _onNumberPressed('8')),
                    _buildNumpadButton('9', () => _onNumberPressed('9')),
                    _buildNumpadButton('⌫', _onBackspace),
                  ],
                ),
                
                Row(
                  children: [
                    _buildNumpadButton('4', () => _onNumberPressed('4')),
                    _buildNumpadButton('5', () => _onNumberPressed('5')),
                    _buildNumpadButton('6', () => _onNumberPressed('6')),
                    _buildNumpadButton('±', () => _onOperatorPressed('-')),
                  ],
                ),
                
                Row(
                  children: [
                    _buildNumpadButton('1', () => _onNumberPressed('1')),
                    _buildNumpadButton('2', () => _onNumberPressed('2')),
                    _buildNumpadButton('3', () => _onNumberPressed('3')),
                    _buildNumpadButton('.', () => _onOperatorPressed('.')),
                  ],
                ),
                
                Row(
                  children: [
                    _buildNumpadButton('RESET', _onClear),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: OutlinedButton(
                          onPressed: () => _onNumberPressed('0'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          child: const Text(
                            '0',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                    _buildNumpadButton('OK', _onConfirm),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Annuleren'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}