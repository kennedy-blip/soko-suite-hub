import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HubTheme {
  static const modes=['Studio Obsidian','Daylight Showcase','High-Contrast Field'];
  static ThemeData build(String mode){
    final dark=mode!='Daylight Showcase';
    final high=mode=='High-Contrast Field';
    final scheme=ColorScheme.fromSeed(seedColor:high?const Color(0xffffc247):const Color(0xff28d7c1),brightness:dark?Brightness.dark:Brightness.light,surface:dark?const Color(0xff101d29):const Color(0xfff4f8f8));
    return ThemeData(useMaterial3:true,colorScheme:scheme,scaffoldBackgroundColor:dark?const Color(0xff07131d):const Color(0xffedf4f3),textTheme:GoogleFonts.manropeTextTheme(dark?ThemeData.dark().textTheme:ThemeData.light().textTheme),inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:scheme.surface.withValues(alpha:.72),border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide(color:scheme.outline.withValues(alpha:.25))),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide(color:scheme.outline.withValues(alpha:.2)))),cardTheme:CardThemeData(color:scheme.surface.withValues(alpha:.72),elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),side:BorderSide(color:scheme.outline.withValues(alpha:.18)))));
  }
}
