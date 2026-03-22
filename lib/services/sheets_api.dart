import 'package:gsheets/gsheets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/task.dart';

class SheetsApi {
  static final _credentials = dotenv.env['GOOGLE_SERVICE_ACCOUNT_JSON'] ?? '';
  static final _spreadsheetId = dotenv.env['GOOGLE_SPREADSHEET_ID'] ?? '';

  static final _gsheets = GSheets(_credentials);
  static Worksheet? _taskSheet;

  static Future<void> init() async {
    try {
      final spreadsheet = await _gsheets.spreadsheet(_spreadsheetId);
      _taskSheet = spreadsheet.worksheetByTitle('Tasks');
      
      if (_taskSheet == null) {
        _taskSheet = await spreadsheet.addWorksheet('Tasks');
      }

      // Asegurar que las cabeceras existen
      final headers = await _taskSheet!.values.row(1);
      if (headers.isEmpty) {
        await _taskSheet!.values.insertRow(1, [
          'id',
          'title',
          'description',
          'isCompleted',
          'createdAt',
          'startTime',
          'endTime',
          'notificationTime',
        ]);
      }
    } catch (e) {
      print('Asegúrate de haber configurado _credentials y _spreadsheetId correctamente. Error: $e');
    }
  }

  static Future<List<Task>> getAllTasks() async {
    if (_taskSheet == null) return [];
    
    try {
      final rows = await _taskSheet!.values.map.allRows();
      if (rows == null) return [];
      return rows.map((row) => Task.fromGsheets(row)).toList();
    } catch (e) {
      print('Error al obtener tareas: $e');
      return [];
    }
  }

  static Future<bool> insertTask(Task task) async {
    if (_taskSheet == null) return false;
    try {
      return await _taskSheet!.values.map.appendRow(task.toGsheets());
    } catch (e) {
      print('Error insertando tarea: $e');
      return false;
    }
  }

  static Future<bool> updateTask(Task task) async {
    if (_taskSheet == null) return false;
    try {
      return await _taskSheet!.values.map.insertRowByKey(task.id, task.toGsheets());
    } catch (e) {
      print('Error actualizando tarea: $e');
      return false;
    }
  }

  static Future<bool> deleteTask(String id) async {
    if (_taskSheet == null) return false;
    try {
      final rowIdx = await _taskSheet!.values.rowIndexOf(id, inColumn: 1);
      if (rowIdx == -1) return false;
      
      return await _taskSheet!.deleteRow(rowIdx);
    } catch (e) {
      print('Error borrando tarea: $e');
      return false;
    }
  }
}
