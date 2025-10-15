import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'profile_screen.dart';
import 'auth_screen.dart';

class BMIScreen extends StatefulWidget {
  const BMIScreen({super.key});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  double _bmiResult = 0.0;
  String _bmiCategory = '';
  bool _showError = false;
  bool _showResult = false;
  bool _isSaving = false;

  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _heightController.text = '185';
    _weightController.text = '77';
  }

  Future<void> _calculateBMI() async {
    final double height = double.tryParse(_heightController.text) ?? 0;
    final double weight = double.tryParse(_weightController.text) ?? 0;

    if (height <= 0 || weight <= 0) {
      setState(() {
        _showError = true;
        _showResult = false;
      });
      return;
    }

    final double heightInMeters = height / 100;
    final double bmi = weight / (heightInMeters * heightInMeters);

    setState(() {
      _bmiResult = double.parse(bmi.toStringAsFixed(2));
      _showError = false;
      _showResult = true;

      if (_bmiResult <= 16) {
        _bmiCategory =
            'Выраженный дефицит массы тела. Советуем набрать вес для здоровья.';
      } else if (_bmiResult < 18.5) {
        _bmiCategory =
            'Недостаточная масса тела. Рекомендуется увеличить массу тела.';
      } else if (_bmiResult < 25) {
        _bmiCategory =
            'Норма. Ваш вес в здоровом диапазоне — поддерживайте его!';
      } else if (_bmiResult < 30) {
        _bmiCategory =
            'Избыточная масса тела или предожирение. Желательно снизить вес для улучшения самочувствия.';
      } else if (_bmiResult < 35) {
        _bmiCategory =
            'Ожирение. Рекомендуется уменьшить вес под контролем специалиста.';
      } else if (_bmiResult < 40) {
        _bmiCategory =
            'Ожирение резкое. Необходимо снижение веса с медицинской поддержкой.';
      } else {
        _bmiCategory =
            'Очень резкое ожирение. Требуется срочная коррекция веса под наблюдением врача.';
      }
    });

    // Сохраняем данные в Supabase
    await _saveBMIData(height, weight, _bmiResult, _bmiCategory);
  }

  Future<void> _saveBMIData(
    double height,
    double weight,
    double bmi,
    String recommendation,
  ) async {
    setState(() {
      _isSaving = true;
    });

    try {
      // Получаем текущего пользователя
      final user = _supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Пользователь не авторизован');
      }

      // Сохраняем данные в таблицу
      await _supabase.from('body_mass_index_calculations').insert({
        'height': height.round(),
        'weight': weight.round(),
        'body_mass_index': bmi,
        'recommendation': recommendation,
        'user_id': user.id,
      });

      // Показываем сообщение об успешном сохранении
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Данные успешно сохранены'),
            backgroundColor: Color.fromARGB(255, 49, 142, 46),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка сохранения: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      // Игнорируем ошибки выхода
    } finally {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AuthScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 237, 239, 241),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 49, 142, 46),
        title: const Text('Индекс массы тела'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _logout,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Индекс массы тела',
                      style: TextStyle(
                        color: Color.fromARGB(255, 49, 142, 46),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Персональные данные',
                            style: TextStyle(
                              color: Color.fromARGB(255, 49, 142, 46),
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _heightController,
                            decoration: const InputDecoration(
                              labelText: 'Рост (см)',
                              hintText: '185',
                              border: UnderlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _weightController,
                            decoration: const InputDecoration(
                              labelText: 'Вес (кг)',
                              hintText: '77',
                              border: UnderlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _calculateBMI,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            49,
                            142,
                            46,
                          ),
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Text(
                                'РАССЧИТАТЬ', // Изменено на "РАССЧИТАТЬ"
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    if (_showError)
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Text(
                          'Заполните все поля',
                          style: TextStyle(color: Colors.red, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    if (_showResult) ...[
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 213, 238, 218),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            const Row(
                              children: [
                                Text(
                                  'Ваш индекс массы тела:',
                                  style: TextStyle(
                                    color: Color.fromARGB(255, 49, 142, 46),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _bmiResult.toString(),
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 49, 142, 46),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _bmiCategory,
                              style: const TextStyle(
                                color: Color(0xFF757575),
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (_isSaving)
                              const Padding(
                                padding: EdgeInsets.only(top: 16),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      height: 16,
                                      width: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Color.fromARGB(255, 49, 142, 46),
                                            ),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Сохранение...',
                                      style: TextStyle(
                                        color: Color.fromARGB(255, 49, 142, 46),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          // Footer TabBar
          Container(
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      // Остаемся на этой же странице
                    },
                    child: const Text(
                      'Калькулятор',
                      style: TextStyle(
                        color: Color.fromARGB(255, 49, 142, 46),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Профиль',
                      style: TextStyle(
                        color: Color.fromARGB(255, 49, 142, 46),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
