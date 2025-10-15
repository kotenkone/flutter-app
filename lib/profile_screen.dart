import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'bmi_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _calculationHistory = [];
  bool _isLoading = true;
  String _userName = 'Имя Фамилия';
  String _userEmail = 'user@example.com';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      // Получаем текущего пользователя
      final user = _supabase.auth.currentUser;

      if (user != null) {
        // Загружаем данные пользователя из Authentication
        setState(() {
          _userEmail = user.email ?? 'user@example.com';
          // Используем user_metadata для имени и фамилии
          final userMetadata = user.userMetadata ?? {};
          final firstName = userMetadata['first_name'] ?? '';
          final lastName = userMetadata['last_name'] ?? '';
          _userName = '$firstName $lastName'.trim();
          if (_userName.isEmpty) {
            _userName = 'Имя Фамилия';
          }
        });

        // Загружаем историю расчетов из таблицы body_mass_index_calculations
        final response = await _supabase
            .from('body_mass_index_calculations')
            .select()
            .eq('user_id', user.id)
            .order('created_at', ascending: false);

        setState(() {
          _calculationHistory = List<Map<String, dynamic>>.from(response);
        });
            }
    } catch (e) {
      // Обработка ошибок загрузки данных
      print('Ошибка загрузки данных: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString).toLocal();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final dateDay = DateTime(date.year, date.month, date.day);

      if (dateDay == today) {
        return 'Сегодня, ${_formatTime(date)}';
      } else if (dateDay == yesterday) {
        return 'Вчера, ${_formatTime(date)}';
      } else {
        return '${_formatDay(date)}, ${_formatTime(date)}';
      }
    } catch (e) {
      return dateString;
    }
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatDay(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 236, 238, 240),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color.fromARGB(255, 49, 142, 46),
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Загрузка данных...',
                          style: TextStyle(
                            color: Color(0xFF757575),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        // Карточка пользователя
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              // Аватарка с зеленым контуром
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(
                                    255,
                                    223,
                                    226,
                                    230,
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color.fromARGB(
                                      255,
                                      49,
                                      142,
                                      46,
                                    ),
                                    width: 3,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Color.fromARGB(255, 49, 142, 46),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Имя Фамилия
                              Text(
                                _userName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF757575),
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Email
                              Text(
                                _userEmail,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF757575),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Карточка активности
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
                              // Надпись Активность
                              const Text(
                                'Активность',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 49, 142, 46),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Всего расчетов: ${_calculationHistory.length}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF757575),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // История расчетов
                        if (_calculationHistory.isNotEmpty)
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
                                  'История расчетов',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color.fromARGB(255, 49, 142, 46),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                for (
                                  int i = 0;
                                  i < _calculationHistory.length;
                                  i++
                                ) ...[
                                  if (i > 0) ...[
                                    const SizedBox(height: 24),
                                    Container(
                                      height: 1,
                                      color: const Color(0xFFD3D3D3),
                                    ),
                                    const SizedBox(height: 24),
                                  ],
                                  // Время расчёта
                                  const Text(
                                    'Время расчёта',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF757575),
                                    ),
                                  ),
                                  Text(
                                    _formatDate(
                                      _calculationHistory[i]['created_at'],
                                    ),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color.fromARGB(255, 49, 142, 46),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Данные роста, веса и ИМТ
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Рост',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF757575),
                                            ),
                                          ),
                                          Text(
                                            '${_calculationHistory[i]['height']} см',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Вес',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF757575),
                                            ),
                                          ),
                                          Text(
                                            '${_calculationHistory[i]['weight']} кг',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Индекс массы тела',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF757575),
                                            ),
                                          ),
                                          Text(
                                            '${_calculationHistory[i]['body_mass_index']}',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Color.fromARGB(
                                                255,
                                                49,
                                                142,
                                                46,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  // Рекомендация
                                  const Text(
                                    'Рекомендация',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF757575),
                                    ),
                                  ),
                                  Text(
                                    _calculationHistory[i]['recommendation'] ??
                                        'Нет рекомендации',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF757575),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        if (_calculationHistory.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 50,
                                  color: Color(0xFFD3D3D3),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Нет данных о расчетах',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF757575),
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Перейдите в калькулятор для создания первого расчета',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFFD3D3D3),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                      ],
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
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BMIScreen(),
                        ),
                      );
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
                      // Остаемся на этой же странице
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
