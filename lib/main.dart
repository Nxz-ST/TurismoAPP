import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://tjhoaynaealbwfacdesx.supabase.co',
    anonKey: 'sb_publishable_WRU6iUu5i5DuiqiB-MXVpw_9KXMGsWm',
  );

  runApp(const RutaAmigaApp());
}

final supabase = Supabase.instance.client;