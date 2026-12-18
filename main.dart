import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

void main() => runApp(const RoyalFarmApp());

class Bird {
  String id, name, sex, breed, born, notes, photo;
  Bird({required this.id, required this.name, required this.sex, required this.breed, required this.born, this.notes='', this.photo=''});
  Map<String,dynamic> toJson()=>{'id':id,'name':name,'sex':sex,'breed':breed,'born':born,'notes':notes,'photo':photo};
  factory Bird.fromJson(Map<String,dynamic> j)=>Bird(id:j['id']??'',name:j['name']??'',sex:j['sex']??'Vavy',breed:j['breed']??'',born:j['born']??'',notes:j['notes']??'',photo:j['photo']??'');
}
class LogEntry {
  String id,birdId,type,date,detail,dose;
  LogEntry({required this.id,required this.birdId,required this.type,required this.date,required this.detail,this.dose=''});
  Map<String,dynamic> toJson()=>{'id':id,'birdId':birdId,'type':type,'date':date,'detail':detail,'dose':dose};
  factory LogEntry.fromJson(Map<String,dynamic> j)=>LogEntry(id:j['id']??'',birdId:j['birdId']??'',type:j['type']??'',date:j['date']??'',detail:j['detail']??'',dose:j['dose']??'');
}
class RoyalFarmApp extends StatelessWidget { const RoyalFarmApp({super.key}); @override Widget build(BuildContext context)=>MaterialApp(title:'Royal Farm',debugShowCheckedModeBanner:false,theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xff286447)),useMaterial3:true),home:const HomePage()); }
class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> {
  List<Bird> birds=[]; List<LogEntry> logs=[]; bool loading=true; int tab=0; DateTime calendarMonth=DateTime.now();
  @override void initState(){super.initState();load();}
  Future<void> load() async {final p=await SharedPreferences.getInstance();setState((){birds=(p.getStringList('birds')??[]).map((e)=>Bird.fromJson(jsonDecode(e))).toList();logs=(p.getStringList('logs')??[]).map((e)=>LogEntry.fromJson(jsonDecode(e))).toList();loading=false;});}
  Future<void> save() async {final p=await SharedPreferences.getInstance();await p.setStringList('birds',birds.map((e)=>jsonEncode(e.toJson())).toList());await p.setStringList('logs',logs.map((e)=>jsonEncode(e.toJson())).toList());}
  int get males=>birds.where((b)=>b.sex=='Lahy').length; int get females=>birds.where((b)=>b.sex=='Vavy').length;
  Future<void> backupData() async {
    try {
      final payload=jsonEncode({'app':'Royal Farm','version':1,'createdAt':DateTime.now().toIso8601String(),'birds':birds.map((b)=>b.toJson()).toList(),'logs':logs.map((l)=>l.toJson()).toList()});
      final dir=await getTemporaryDirectory();
      final file=File('${dir.path}/royal_farm_backup_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.json');
      await file.writeAsString(payload);
      await Share.shareXFiles([XFile(file.path)],text:'Sauvegarde Royal Farm');
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Tsy tontosa ny sauvegarde: $e')));
    }
  }
  Future<void> restoreData() async {
    try {
      final result=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['json'],withData:true);
      if(result==null || result.files.single.bytes==null) return;
      final decoded=jsonDecode(utf8.decode(result.files.single.bytes!)) as Map<String,dynamic>;
      if(decoded['app']!='Royal Farm' || decoded['version']!=1 || decoded['birds'] is! List || decoded['logs'] is! List) throw const FormatException('Rakitra sauvegarde tsy mifanaraka.');
      final newBirds=(decoded['birds'] as List).map((e)=>Bird.fromJson(Map<String,dynamic>.from(e))).toList();
      final newLogs=(decoded['logs'] as List).map((e)=>LogEntry.fromJson(Map<String,dynamic>.from(e))).toList();
      if(!mounted) return;
      final confirm=await showDialog<bool>(context:context,builder:(d)=>AlertDialog(title:const Text('Hamerina sauvegarde?'),content:const Text('Hisolo ny rakitra misy ankehitriny ny données ao amin’ity sauvegarde ity.'),actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Ajanona')),FilledButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Tohizo'))]));
      if(confirm!=true) return;
      birds=newBirds; logs=newLogs; await save(); if(mounted){setState((){});ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Tafaverina ny sauvegarde.')));}
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Tsy nety ny restauration: $e')));
    }
  }

  @override Widget build(BuildContext context){return Scaffold(appBar:AppBar(title:const Text('🐓 Royal Farm',style:TextStyle(fontWeight:FontWeight.bold)),actions:[IconButton(tooltip:'Sauvegarde',onPressed:backupData,icon:const Icon(Icons.backup)),IconButton(tooltip:'Boky fitantanana',onPressed:()=>showLogs(),icon:const Icon(Icons.menu_book))]),body:loading?const Center(child:CircularProgressIndicator()):IndexedStack(index:tab,children:[dashboard(),birdList(),productionPage()]),floatingActionButton:tab==1?FloatingActionButton.extended(onPressed:addBird,icon:const Icon(Icons.add),label:const Text('Ampidiro akoho')):null,bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home),label:'Fandraisana'),NavigationDestination(icon:Icon(Icons.pets_outlined),selectedIcon:Icon(Icons.pets),label:'Akoho'),NavigationDestination(icon:Icon(Icons.egg_alt_outlined),selectedIcon:Icon(Icons.egg_alt),label:'Atody') ]));}
  Widget dashboard()=>ListView(padding:const EdgeInsets.all(16),children:[Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(20)),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Tongasoa eto amin’ny Royal Farm',style:TextStyle(fontSize:21,fontWeight:FontWeight.bold)),SizedBox(height:6),Text('Fitantanana sy fanaraha-maso ny fiompiana akoho.')]),),const SizedBox(height:16),Row(children:[stat('Akoho rehetra',birds.length,Icons.pets),const SizedBox(width:10),stat('Lahy',males,Icons.male),const SizedBox(width:10),stat('Vavy',females,Icons.female)]),const SizedBox(height:20),const Text('Asa haingana',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:8),Wrap(spacing:8,runSpacing:8,children:[ActionChip(avatar:const Icon(Icons.add),label:const Text('Manampy akoho'),onPressed:()=>setState(()=>tab=1)),ActionChip(avatar:const Icon(Icons.medical_services),label:const Text('Fitsaboana'),onPressed:()=>addLog('Fitsaboana')),ActionChip(avatar:const Icon(Icons.vaccines),label:const Text('Vaksiny'),onPressed:()=>addLog('Vaksiny')),ActionChip(avatar:const Icon(Icons.health_and_safety),label:const Text('Odin-kankana'),onPressed:()=>addLog('Odin-kankana')),ActionChip(avatar:const Icon(Icons.egg),label:const Text('Rakitra atody'),onPressed:()=>setState(()=>tab=2)),ActionChip(avatar:const Icon(Icons.calendar_month),label:const Text('Kalandrie / Boky'),onPressed:showLogs),ActionChip(avatar:const Icon(Icons.backup),label:const Text('Sauvegarde'),onPressed:backupData),ActionChip(avatar:const Icon(Icons.restore),label:const Text('Restauration'),onPressed:restoreData)]),const SizedBox(height:20),const Text('Rakitra farany',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),...logs.reversed.take(5).map((l)=>ListTile(leading:const Icon(Icons.event_note),title:Text(l.type),subtitle:Text('${birdName(l.birdId)} • ${l.date}'),dense:true))]);
  Widget stat(String label,int n,IconData icon)=>Expanded(child:Card(child:Padding(padding:const EdgeInsets.symmetric(vertical:16,horizontal:8),child:Column(children:[Icon(icon,color:Theme.of(context).colorScheme.primary),Text('$n',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold)),Text(label,textAlign:TextAlign.center,style:const TextStyle(fontSize:12))]))));
  Widget birdList()=>birds.isEmpty?const Center(child:Text('Mbola tsy misy akoho voasoratra.\nTsindrio “Ampidiro akoho”.',textAlign:TextAlign.center)):ListView.builder(padding:const EdgeInsets.all(12),itemCount:birds.length,itemBuilder:(c,i){final b=birds[i];return Card(child:ListTile(leading:CircleAvatar(backgroundImage:b.photo.isNotEmpty&&File(b.photo).existsSync()?FileImage(File(b.photo)):null,child:b.photo.isEmpty?const Icon(Icons.pets):null),title:Text(b.name,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('${b.sex} • ${b.breed}\nTeraka: ${b.born}'),isThreeLine:true,trailing:const Icon(Icons.chevron_right),onTap:()=>birdDetail(b)));});
  Widget productionPage(){
    final eggLogs=logs.where((e)=>e.type=='Atody').toList();
    final total=eggLogs.fold<int>(0,(sum,e)=>sum+(int.tryParse(e.detail)??0));
    final first=DateTime(calendarMonth.year,calendarMonth.month,1);
    final days=DateTime(calendarMonth.year,calendarMonth.month+1,0).day;
    final offset=first.weekday-1;
    final monthTotal=eggLogs.where((e){final d=DateTime.tryParse(e.date);return d!=null&&d.year==calendarMonth.year&&d.month==calendarMonth.month;}).fold<int>(0,(sum,e)=>sum+(int.tryParse(e.detail)??0));
    final cells=<Widget>[];
    for(var i=0;i<offset;i++){cells.add(const SizedBox(height:44));}
    for(var day=1;day<=days;day++){
      final count=eggLogs.where((e){final d=DateTime.tryParse(e.date);return d!=null&&d.year==calendarMonth.year&&d.month==calendarMonth.month&&d.day==day;}).fold<int>(0,(sum,e)=>sum+(int.tryParse(e.detail)??0));
      cells.add(Container(height:44,margin:const EdgeInsets.all(2),decoration:BoxDecoration(color:count>0?Theme.of(context).colorScheme.primaryContainer:null,borderRadius:BorderRadius.circular(8)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text('$day',style:const TextStyle(fontWeight:FontWeight.w600)),if(count>0)Text('$count',style:TextStyle(fontSize:11,color:Theme.of(context).colorScheme.primary,fontWeight:FontWeight.bold))])));
    }
    return ListView(padding:const EdgeInsets.all(16),children:[
      const Text('Fanaraha-maso ny atody',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      const SizedBox(height:8),
      Card(child:Padding(padding:const EdgeInsets.all(14),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Atody voarakitra rehetra'),Text('$total',style:const TextStyle(fontSize:26,fontWeight:FontWeight.bold))]),Column(crossAxisAlignment:CrossAxisAlignment.end,children:[const Text('Amin’ity volana ity'),Text('$monthTotal',style:const TextStyle(fontSize:26,fontWeight:FontWeight.bold))])]))),
      const SizedBox(height:8),
      FilledButton.icon(onPressed:()=>addLog('Atody'),icon:const Icon(Icons.add),label:const Text('Raketo ny atody')),
      const SizedBox(height:16),
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[IconButton(onPressed:()=>setState(()=>calendarMonth=DateTime(calendarMonth.year,calendarMonth.month-1)),icon:const Icon(Icons.chevron_left)),Text(DateFormat('MMMM yyyy','fr').format(calendarMonth),style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),IconButton(onPressed:()=>setState(()=>calendarMonth=DateTime(calendarMonth.year,calendarMonth.month+1)),icon:const Icon(Icons.chevron_right))]),
      const Row(children:[Expanded(child:Center(child:Text('Al')),),Expanded(child:Center(child:Text('Tal'))),Expanded(child:Center(child:Text('Alr'))),Expanded(child:Center(child:Text('Alk'))),Expanded(child:Center(child:Text('Zom'))),Expanded(child:Center(child:Text('Sab'))),Expanded(child:Center(child:Text('Ala')))]),
      const SizedBox(height:6),GridView.count(crossAxisCount:7,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),children:cells),
      const SizedBox(height:12),const Text('Tantaran’ny fanatodizana',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
      ...eggLogs.reversed.map((e)=>ListTile(leading:const Icon(Icons.egg),title:Text('${e.detail} atody'),subtitle:Text('${birdName(e.birdId)} • ${e.date}')))
    ]);
  }
  String birdName(String id)=>birds.where((b)=>b.id==id).map((b)=>b.name).firstOrNull??'Tsy voafaritra';
  Future<void> addBird() async {final name=TextEditingController(),breed=TextEditingController(),born=TextEditingController(),notes=TextEditingController();String sex='Vavy',photo='';await showDialog(context:context,builder:(d)=>StatefulBuilder(builder:(d,setD)=>AlertDialog(title:const Text('Akoho vaovao'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:const InputDecoration(labelText:'Anarana / laharana')),DropdownButtonFormField(value:sex,decoration:const InputDecoration(labelText:'Sokajy'),items:['Lahy','Vavy','Zanak’akoho'].map((s)=>DropdownMenuItem(value:s,child:Text(s))).toList(),onChanged:(v)=>setD(()=>sex=v??'Vavy')),TextField(controller:breed,decoration:const InputDecoration(labelText:'Karazana / race')),TextField(controller:born,decoration:const InputDecoration(labelText:'Daty nahaterahana (oh: 2026-01-10)')),TextField(controller:notes,decoration:const InputDecoration(labelText:'Fanamarihana')),TextButton.icon(onPressed:()async{final x=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:75);if(x!=null){final dir=await getApplicationDocumentsDirectory();final ext=x.path.contains('.')?x.path.substring(x.path.lastIndexOf('.')):'.jpg';final saved=await File(x.path).copy('${dir.path}/bird_${DateTime.now().microsecondsSinceEpoch}$ext');setD(()=>photo=saved.path);}},icon:const Icon(Icons.photo),label:Text(photo.isEmpty?'Misafidiana sary':'Sary voafidy'))])),actions:[TextButton(onPressed:()=>Navigator.pop(d),child:const Text('Ajanona')),FilledButton(onPressed:(){if(name.text.trim().isEmpty)return;birds.add(Bird(id:DateTime.now().microsecondsSinceEpoch.toString(),name:name.text.trim(),sex:sex,breed:breed.text,born:born.text,notes:notes.text,photo:photo));save();setState((){});Navigator.pop(d);},child:const Text('Tehirizo'))])));}
  Future<void> birdDetail(Bird b) async {await showModalBottomSheet(context:context,isScrollControlled:true,builder:(d)=>Padding(padding:const EdgeInsets.all(20),child:Wrap(children:[Text(b.name,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),ListTile(title:const Text('Sokajy'),subtitle:Text(b.sex)),ListTile(title:const Text('Karazana'),subtitle:Text(b.breed)),ListTile(title:const Text('Daty nahaterahana'),subtitle:Text(b.born)),if(b.notes.isNotEmpty)ListTile(title:const Text('Fanamarihana'),subtitle:Text(b.notes)),Wrap(spacing:8,children:[FilledButton.icon(onPressed:(){Navigator.pop(d);addLog('Fitsaboana',bird:b);},icon:const Icon(Icons.medical_services),label:const Text('Fitsaboana')),OutlinedButton.icon(onPressed:(){Navigator.pop(d);addLog('Atody',bird:b);},icon:const Icon(Icons.egg),label:const Text('Atody')),TextButton.icon(onPressed:(){birds.remove(b);save();setState((){});Navigator.pop(d);},icon:const Icon(Icons.delete_outline),label:const Text('Fafao'))])])));}
  Future<void> addLog(String type,{Bird? bird}) async {final detail=TextEditingController(),dose=TextEditingController();String birdId=bird?.id??(birds.isNotEmpty?birds.first.id:'');if(birds.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Ampidiro aloha ny akoho.')));return;}await showDialog(context:context,builder:(d)=>AlertDialog(title:Text(type),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[DropdownButtonFormField(value:birdId,decoration:const InputDecoration(labelText:'Akoho'),items:birds.map((b)=>DropdownMenuItem(value:b.id,child:Text(b.name))).toList(),onChanged:(v)=>birdId=v??birdId),TextField(controller:detail,decoration:InputDecoration(labelText:type=='Atody'?'Isan’ny atody':'Antsipiriany')),if(type!='Atody')TextField(controller:dose,decoration:const InputDecoration(labelText:'Dose / fanafody')),])),actions:[TextButton(onPressed:()=>Navigator.pop(d),child:const Text('Ajanona')),FilledButton(onPressed:(){if(detail.text.trim().isEmpty)return;logs.add(LogEntry(id:DateTime.now().microsecondsSinceEpoch.toString(),birdId:birdId,type:type,date:DateFormat('yyyy-MM-dd').format(DateTime.now()),detail:detail.text,dose:dose.text));save();setState((){});Navigator.pop(d);},child:const Text('Tehirizo'))]));}
  Future<void> showLogs() async {await showModalBottomSheet(context:context,isScrollControlled:true,builder:(d)=>SizedBox(height:MediaQuery.of(context).size.height*.75,child:Column(children:[const Padding(padding:EdgeInsets.all(16),child:Text('Boky fitantanana',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold))),Expanded(child:logs.isEmpty?const Center(child:Text('Tsy mbola misy rakitra.')):ListView(children:logs.reversed.map((l)=>ListTile(leading:Icon(l.type=='Atody'?Icons.egg:Icons.medical_services),title:Text('${l.type}: ${l.detail}'),subtitle:Text('${birdName(l.birdId)} • ${l.date}${l.dose.isEmpty?'':' • Dose: ${l.dose}'}'))).toList()))])));}
}
