import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_entry.dart';
import '../models/field_note.dart';

class LocalStore {
  LocalStore._(this.prefs);
  final SharedPreferences prefs;
  static Future<LocalStore> open() async => LocalStore._(await SharedPreferences.getInstance());
  List<AppEntry> loadApps(){final raw=prefs.getString('catalog');if(raw==null)return seedApps();try{return (jsonDecode(raw) as List).map((e)=>AppEntry.fromJson(Map<String,dynamic>.from(e))).toList();}catch(_){return seedApps();}}
  Future<void> saveApps(List<AppEntry> v)=>prefs.setString('catalog',jsonEncode(v.map((e)=>e.toJson()).toList()));
  List<FieldNote> loadNotes(){final raw=prefs.getString('field_notes');if(raw==null)return [];try{return (jsonDecode(raw) as List).map((e)=>FieldNote.fromJson(Map<String,dynamic>.from(e))).toList();}catch(_){return [];}}
  Future<void> saveNotes(List<FieldNote> v)=>prefs.setString('field_notes',jsonEncode(v.map((e)=>e.toJson()).toList()));
  String get theme=>prefs.getString('theme')??'Studio Obsidian';
  Future<void> saveTheme(String v)=>prefs.setString('theme',v);
  bool get isAdmin=>prefs.getBool('admin')??true;
  Future<void> saveAdmin(bool v)=>prefs.setBool('admin',v);
  Future<void> exportManifest(String value)=>prefs.setString('last_manifest',value);
  int get usedBytes=>prefs.getString('catalog')?.length??0 + (prefs.getString('field_notes')?.length??0);
}
