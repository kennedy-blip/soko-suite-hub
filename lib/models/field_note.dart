enum NoteStatus { open, inProgress, resolved }
class FieldNote {
  const FieldNote({required this.id,required this.appId,required this.title,required this.body,required this.device,required this.priority,required this.createdAt,required this.status});
  final String id,appId,title,body,device,priority;
  final DateTime createdAt;
  final NoteStatus status;
  FieldNote copyWith({NoteStatus? status})=>FieldNote(id:id,appId:appId,title:title,body:body,device:device,priority:priority,createdAt:createdAt,status:status??this.status);
  Map<String,dynamic> toJson()=>{'id':id,'appId':appId,'title':title,'body':body,'device':device,'priority':priority,'createdAt':createdAt.toIso8601String(),'status':status.name};
  factory FieldNote.fromJson(Map<String,dynamic> j)=>FieldNote(id:j['id']??'',appId:j['appId']??'',title:j['title']??'',body:j['body']??'',device:j['device']??'',priority:j['priority']??'Normal',createdAt:DateTime.tryParse(j['createdAt']??'')??DateTime.now(),status:NoteStatus.values.firstWhere((e)=>e.name==j['status'],orElse:()=>NoteStatus.open));
}
