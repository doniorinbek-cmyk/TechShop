
import 'package:firebase_ai/firebase_ai.dart';

class TechAIService {
  late final GenerativeModel _model;
  late final ChatSession _chat;

  TechAIService() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.5-flash-lite',
      systemInstruction: Content.system(
        'Ты TechAI — консультант интернет-магазина электроники TechShop. '
        'Помогай выбирать смартфоны, ноутбуки, компьютеры и аксессуары. '
        'Объясняй характеристики простым языком. '
        'Отвечай на русском языке, если пользователь пишет по-русски. '
        'Не выдумывай наличие товаров, цены и характеристики.'
      ),
    );

    _chat = _model.startChat();
  }

  Future<String> sendMessage(String message) async {
    if (message.trim().isEmpty) {
      throw ArgumentError('Сообщение не может быть пустым');
    }

    final response = await _chat.sendMessage(
      Content.text(message.trim()),
    );

    return response.text ?? 'Не удалось получить ответ.';
  }
}
