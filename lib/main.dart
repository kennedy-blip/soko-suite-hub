import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'models/app_entry.dart';
import 'models/field_note.dart';
import 'storage/local_store.dart';
import 'theme/app_theme.dart';
import 'screens/catalog_screen.dart';
import 'screens/releases_screen.dart';
import 'screens/field_notes_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/home_beacon_screen.dart';

Future<void> main() async { WidgetsFlutterBinding.ensureInitialized(); runApp(const SokoSuiteApp()); }

class SokoSuiteApp extends StatefulWidget { const SokoSuiteApp({super.key}); @override State<SokoSuiteApp> createState()=>_SokoSuiteAppState(); }
class _SokoSuiteAppState extends State<SokoSuiteApp> {
 LocalStore? store; List<AppEntry> apps=[]; List<FieldNote> notes=[]; String theme='Studio Obsidian'; bool admin=true; bool loading=true; int tab=0;
 @override void initState(){super.initState();_load();}
 Future<void> _load() async {final s=await LocalStore.open();if(!mounted)return;setState((){store=s;apps=s.loadApps();notes=s.loadNotes();theme=s.theme;admin=s.isAdmin;loading=false;});}
 Future<void> _saveApps() async {await store?.saveApps(apps);if(mounted)setState((){});}
 Future<void> _saveNotes() async {await store?.saveNotes(notes);if(mounted)setState((){});}
 Future<void> _deleteApp(AppEntry app) async {if(!admin)return;final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Delete application?'),content:Text('Remove '+app.name+' from this local portfolio? Existing field notes are retained.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Delete'))]));if(ok==true){apps=apps.where((a)=>a.id!=app.id).toList();await _saveApps();}}
 void _pin(AppEntry a){apps=apps.map((x)=>x.id==a.id?x.copyWith(pinned:!x.pinned):x).toList();_saveApps();}
 Future<void> _launch(String value) async {if(value.trim().isEmpty){_toast('No release URL has been configured yet.');return;}final parsed=Uri.tryParse(value);final uri=parsed!=null&&parsed.hasScheme?parsed:Uri.base.resolve(value);if(!uri.hasScheme){_toast('This URL is not valid.');return;}if(!await launchUrl(uri,mode:LaunchMode.externalApplication)){_toast('Could not open this link. Check connectivity and the URL.');}}
 void _toast(String s){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
 Future<void> _editApp([AppEntry? existing]) async {
  if(!admin)return;
  final name=TextEditingController(text:existing?.name??'');final sector=TextEditingController(text:existing?.sector??'Commerce & Ops');final desc=TextEditingController(text:existing?.description??'');final web=TextEditingController(text:existing?.webUrl??'');final apk=TextEditingController(text:existing?.apkUrl??'');final version=TextEditingController(text:existing?.version??'v1.0.0');final engine=TextEditingController(text:existing?.engine??'Offline-first');final qa=TextEditingController(text:existing?.qa??'');Readiness readiness=existing?.readiness??Readiness.inQa;
  final result=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(title:Text(existing==null?'Add portfolio app':'Edit release details'),content:SizedBox(width:480,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:const InputDecoration(labelText:'Application name')),TextField(controller:sector,decoration:const InputDecoration(labelText:'Sector')),TextField(controller:desc,decoration:const InputDecoration(labelText:'Description')),TextField(controller:web,decoration:const InputDecoration(labelText:'Web URL')),TextField(controller:apk,decoration:const InputDecoration(labelText:'APK / releases URL')),TextField(controller:version,decoration:const InputDecoration(labelText:'Version tag')),TextField(controller:engine,decoration:const InputDecoration(labelText:'Offline engine')),TextField(controller:qa,decoration:const InputDecoration(labelText:'QA notes')),DropdownButtonFormField<Readiness>(value:readiness,decoration:const InputDecoration(labelText:'Readiness'),items:Readiness.values.map((v)=>DropdownMenuItem(value:v,child:Text(v.name))).toList(),onChanged:(v){if(v!=null)setD(()=>readiness=v);})]))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Save'))])));
  if(result==true&&name.text.trim().isNotEmpty){final entry=AppEntry(id:existing?.id??DateTime.now().microsecondsSinceEpoch.toString(),name:name.text.trim(),sector:sector.text.trim(),description:desc.text.trim(),webUrl:web.text.trim(),apkUrl:apk.text.trim(),version:version.text.trim(),engine:engine.text.trim(),readiness:readiness,qa:qa.text.trim(),pinned:existing?.pinned??false);if(existing==null){apps=[...apps,entry];}else{apps=apps.map((a)=>a.id==existing.id?entry:a).toList();}await _saveApps();}
  for(final c in [name,sector,desc,web,apk,version,engine,qa]){c.dispose();}
 }
 Future<void> _addNote() async {
  final title=TextEditingController(),body=TextEditingController(),device=TextEditingController(text:'Android field device');String? appId=apps.isEmpty?null:apps.first.id;String priority='Normal';
  final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(title:const Text('New field observation'),content:SizedBox(width:460,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:title,decoration:const InputDecoration(labelText:'Observation title')),DropdownButtonFormField<String>(value:appId,decoration:const InputDecoration(labelText:'Application'),items:apps.map((a)=>DropdownMenuItem(value:a.id,child:Text(a.name))).toList(),onChanged:(v)=>setD(()=>appId=v)),TextField(controller:device,decoration:const InputDecoration(labelText:'Device / location')),DropdownButtonFormField<String>(value:priority,decoration:const InputDecoration(labelText:'Priority'),items:['Low','Normal','High','Critical'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setD(()=>priority=v??'Normal')),TextField(controller:body,minLines:3,maxLines:5,decoration:const InputDecoration(labelText:'Observation and suggested improvement'))]))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Save note'))])));
  if(ok==true&&title.text.trim().isNotEmpty&&body.text.trim().isNotEmpty){notes=[FieldNote(id:DateTime.now().microsecondsSinceEpoch.toString(),appId:appId??'',title:title.text.trim(),body:body.text.trim(),device:device.text.trim(),priority:priority,createdAt:DateTime.now(),status:NoteStatus.open),...notes];await _saveNotes();}
  title.dispose();body.dispose();device.dispose();
 }
 void _status(FieldNote note,NoteStatus status){notes=notes.map((n)=>n.id==note.id?n.copyWith(status:status):n).toList();_saveNotes();}
 Future<void> _export() async {final data=jsonEncode({'product':'SokoSuite Hub','exportedAt':DateTime.now().toIso8601String(),'apps':apps.map((a)=>a.toJson()).toList(),'fieldNotes':notes.map((n)=>n.toJson()).toList()});await Clipboard.setData(ClipboardData(text:data));await store?.exportManifest(data);_toast('Portfolio manifest copied to clipboard.');}
 void _setTheme(String v){setState(()=>theme=v);store?.saveTheme(v);}
 void _setRole(bool v){setState(()=>admin=v);store?.saveAdmin(v);}
 @override Widget build(BuildContext context){return MaterialApp(debugShowCheckedModeBanner:false,title:'SokoSuite Hub',theme:HubTheme.build(theme),home:loading?const Scaffold(body:Center(child:CircularProgressIndicator())):_shell());}
 Widget _shell() {
  final pages = <Widget>[
    CatalogScreen(
      apps: apps,
      admin: admin,
      onPin: _pin,
      onLaunch: (app) => _launch(app.webUrl),
      onDownload: (app) => _launch(app.apkUrl),
      onEdit: _editApp,
      onDelete: _deleteApp,
      onAdd: () => _editApp(),
    ),
    ReleasesScreen(apps: apps, admin: admin, onEdit: _editApp),
    FieldNotesScreen(notes: notes, apps: apps, admin: admin, onAdd: _addNote, onStatus: _status),
    const HomeBeaconScreen(),
    SettingsScreen(
      theme: theme,
      onTheme: _setTheme,
      admin: admin,
      onRole: _setRole,
      storageBytes: store?.usedBytes ?? 0,
      onExport: _export,
      onDownload: () => _launch('https://github.com/kennedy-blip/soko-suite-hub/releases/latest/download/soko-suite-hub.apk'),
    ),
  ];
  final labels = ['Catalog', 'Releases', 'Field Notes', 'Home Beacon', 'Settings'];
  final icons = [Icons.grid_view_rounded, Icons.rocket_launch_outlined, Icons.fact_check_outlined, Icons.campaign_outlined, Icons.tune_rounded];
  return Scaffold(
    body: Stack(
      children: [
        const _GlowBackdrop(),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xff1fd6c0), Color(0xff4d8cff)]),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.hub_rounded, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('SokoSuite Hub', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                              Text('FIELD OPERATIONS · PORTFOLIO CONTROL', style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.2)),
                            ],
                          ),
                        ),
                        if (wide) Text(admin ? 'LEAD ARCHITECT' : 'FIELD REVIEWER', style: Theme.of(context).textTheme.labelSmall),
                        IconButton(onPressed: () => setState(() => tab = 3), icon: const Icon(Icons.account_circle_outlined)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        if (wide)
                          NavigationRail(
                            selectedIndex: tab,
                            onDestinationSelected: (value) => setState(() => tab = value),
                            labelType: NavigationRailLabelType.all,
                            destinations: List.generate(labels.length, (i) => NavigationRailDestination(icon: Icon(icons[i]), label: Text(labels[i]))),
                          ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(16, 4, 16, wide ? 16 : 8),
                            child: Column(
                              children: [
                                if (tab == 0) _overview(context),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(22),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                                      child: Container(
                                        color: Theme.of(context).colorScheme.surface.withValues(alpha: .28),
                                        child: AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 260),
                                          child: Padding(
                                            key: ValueKey(tab),
                                            padding: const EdgeInsets.all(12),
                                            child: pages[tab],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!wide)
                    NavigationBar(
                      selectedIndex: tab,
                      onDestinationSelected: (value) => setState(() => tab = value),
                      destinations: List.generate(labels.length, (i) => NavigationDestination(icon: Icon(icons[i]), label: labels[i])),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
 }
 Widget _overview(BuildContext context){final ready=apps.where((a)=>a.readiness==Readiness.ready).length;return Padding(padding:const EdgeInsets.only(bottom:8),child:Row(children:[Expanded(child:_Metric(label:'APPLICATIONS',value:apps.length.toString(),icon:Icons.apps)),const SizedBox(width:8),Expanded(child:_Metric(label:'RELEASE READY',value:ready.toString(),icon:Icons.verified_outlined)),const SizedBox(width:8),Expanded(child:_Metric(label:'OPEN NOTES',value:notes.where((n)=>n.status!=NoteStatus.resolved).length.toString(),icon:Icons.assignment_late_outlined))]));}
}
class _Metric extends StatelessWidget{const _Metric({required this.label,required this.value,required this.icon});final String label,value;final IconData icon;@override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(11),child:Row(children:[Icon(icon,size:18,color:Theme.of(context).colorScheme.primary),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),Text(label,style:Theme.of(context).textTheme.labelSmall,maxLines:1,overflow:TextOverflow.ellipsis)]))])));}
class _GlowBackdrop extends StatelessWidget{const _GlowBackdrop();@override Widget build(BuildContext context)=>Positioned.fill(child:IgnorePointer(child:CustomPaint(painter:_GlowPainter(Theme.of(context).brightness==Brightness.dark))));}
class _GlowPainter extends CustomPainter{_GlowPainter(this.dark);final bool dark;@override void paint(Canvas canvas,Size size){final p=Paint()..maskFilter=const MaskFilter.blur(BlurStyle.normal,90);p.color=(dark?const Color(0xff087f85):const Color(0xff8ce5d0)).withValues(alpha:.16);canvas.drawCircle(Offset(size.width*.88,size.height*.12),150,p);p.color=(dark?const Color(0xff254f9b):const Color(0xffe9bd72)).withValues(alpha:.12);canvas.drawCircle(Offset(size.width*.05,size.height*.8),180,p);}@override bool shouldRepaint(covariant _GlowPainter old)=>old.dark!=dark;}
