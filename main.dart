// Flutter 3.50 marks the Material library as deprecated during its package transition.
// The app intentionally continues using Flutter's bundled Material widgets.
// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'api.dart';

const cyan = Color(0xFF16C9E8);
const violet = Color(0xFF7655F5);
final RouteObserver<ModalRoute<dynamic>> appRouteObserver = RouteObserver<ModalRoute<dynamic>>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  Api.token = prefs.getString('session_token');
  runApp(EFPersianApp(initialDark: prefs.getBool('dark_mode') ?? true));
}

class EFPersianApp extends StatefulWidget {
  final bool initialDark;
  const EFPersianApp({super.key, required this.initialDark});
  @override State<EFPersianApp> createState() => _EFPersianAppState();
}
class _EFPersianAppState extends State<EFPersianApp> {
  late bool dark = widget.initialDark;
  void setDark(bool value) async { setState(() => dark = value); (await SharedPreferences.getInstance()).setBool('dark_mode', value); }
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'EF Persian', locale: const Locale('fa'), supportedLocales: const [Locale('fa'), Locale('en')], localizationsDelegates: GlobalMaterialLocalizations.delegates, themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: violet, brightness: Brightness.light), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF4F5FA), appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0), cardTheme: CardThemeData(elevation: 0, margin: const EdgeInsets.symmetric(vertical: 6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: const Color(0xFF7655F5).withValues(alpha: .10)))), inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: const Color(0xFF7655F5).withValues(alpha: .045), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: const Color(0xFF7655F5).withValues(alpha: .14))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: violet, width: 1.5))), navigationBarTheme: const NavigationBarThemeData(height: 68, labelBehavior: NavigationDestinationLabelBehavior.alwaysShow)),
    darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: violet, brightness: Brightness.dark, surface: const Color(0xFF151725)), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFF0C0E18), appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0), cardTheme: CardThemeData(elevation: 0, margin: const EdgeInsets.symmetric(vertical: 6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: const Color(0xFF16C9E8).withValues(alpha: .12)))), inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white.withValues(alpha: .035), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.white.withValues(alpha: .09))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: cyan, width: 1.5))), navigationBarTheme: const NavigationBarThemeData(height: 68, labelBehavior: NavigationDestinationLabelBehavior.alwaysShow)),
    home: AuthGate(onTheme: setDark, dark: dark),
    navigatorObservers: [appRouteObserver],
  );
}

class AuthGate extends StatefulWidget { final ValueChanged<bool> onTheme; final bool dark; const AuthGate({super.key, required this.onTheme, required this.dark}); @override State<AuthGate> createState()=>_AuthGateState(); }
class _AuthGateState extends State<AuthGate> {
  bool loading = true; Map<String,dynamic>? user;
  @override void initState(){super.initState(); _restore();}
  Future<void> _restore() async { if(Api.token!=null){try{final d=await Api.me(); user=Map<String,dynamic>.from(d['user']);}catch(_){Api.token=null; (await SharedPreferences.getInstance()).remove('session_token');}} if(mounted)setState(()=>loading=false); }
  Future<void> signedIn(Map<String,dynamic> u,String token) async {Api.token=token; (await SharedPreferences.getInstance()).setString('session_token',token); setState(()=>user=u);}
  Future<void> signedOut() async {try{await Api.logout();}catch(_){} Api.token=null; (await SharedPreferences.getInstance()).remove('session_token'); if(mounted)setState(()=>user=null);}
  @override Widget build(BuildContext context){if(loading)return const Scaffold(body:Center(child:CircularProgressIndicator())); if(user==null)return LoginPage(onSignedIn:signedIn); return HomeShell(user:user!,onLogout:signedOut,onTheme:widget.onTheme,dark:widget.dark,onUserChanged:(u)=>setState(()=>user=u));}
}

class LoginPage extends StatefulWidget {final Future<void> Function(Map<String,dynamic>,String) onSignedIn; const LoginPage({super.key,required this.onSignedIn}); @override State<LoginPage> createState()=>_LoginPageState();}
class _LoginPageState extends State<LoginPage>{final form=GlobalKey<FormState>(); final username=TextEditingController(),name=TextEditingController(),password=TextEditingController(); bool register=false,busy=false,obscure=true; String? error;
 Future<void> submit() async {if(!form.currentState!.validate())return;setState(() { busy=true; error=null; });try{if(register){await Api.register(username.text.trim(),name.text.trim(),password.text); if(mounted)setState(()=>register=false); _msg('حساب ساخته شد؛ حالا وارد شوید.');}else{final d=await Api.login(username.text.trim(),password.text); await widget.onSignedIn(Map<String,dynamic>.from(d['user']),d['token'].toString());}}catch(e){if(mounted)setState(()=>error=e.toString());}finally{if(mounted)setState(()=>busy=false);}}
 @override void dispose(){username.dispose();name.dispose();password.dispose();super.dispose();}
 void _msg(String s)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));
 @override Widget build(BuildContext context)=>Scaffold(body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),child:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,children:[Container(width:100,height:100,decoration:BoxDecoration(borderRadius:BorderRadius.circular(28),gradient:const LinearGradient(colors:[cyan,violet])),child:const Icon(Icons.sports_soccer,color:Colors.white,size:54)),const SizedBox(height:18),const Text('EF PERSIAN',style:TextStyle(fontSize:27,fontWeight:FontWeight.w900,letterSpacing:2)),const SizedBox(height:6),Text(register?'ساخت حساب کاربری':'به دنیای ای‌فوتبال خوش آمدی',style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:28),TextFormField(controller:username,decoration:const InputDecoration(labelText:'نام کاربری',prefixIcon:Icon(Icons.person_outline),border:OutlineInputBorder()),validator:(v)=>v==null||v.trim().length<3?'حداقل ۳ نویسه وارد کن':null),if(register)...[const SizedBox(height:12),TextFormField(controller:name,decoration:const InputDecoration(labelText:'نام نمایشی',prefixIcon:Icon(Icons.badge_outlined),border:OutlineInputBorder()),validator:(v)=>v==null||v.trim().length<2?'حداقل ۲ نویسه وارد کن':null )],const SizedBox(height:12),TextFormField(controller:password,obscureText:obscure,decoration:InputDecoration(labelText:'رمز عبور',prefixIcon:const Icon(Icons.lock_outline),suffixIcon:IconButton(onPressed:()=>setState(()=>obscure=!obscure),icon:Icon(obscure?Icons.visibility:Icons.visibility_off)),border:const OutlineInputBorder()),validator:(v)=>v==null||v.length<10?'رمز عبور باید حداقل ۱۰ نویسه باشد':null),if(error!=null)...[const SizedBox(height:12),Text(error!,style:const TextStyle(color:Colors.red))],const SizedBox(height:20),SizedBox(width:double.infinity,height:50,child:FilledButton(onPressed:busy?null:submit,child:busy?const CircularProgressIndicator():Text(register?'ثبت‌نام':'ورود'))),TextButton(onPressed:busy?null:()=>setState(() { register=!register; error=null; }),child:Text(register?'قبلاً حساب داری؟ ورود':'حساب نداری؟ ثبت‌نام'))]))))));}

class HomeShell extends StatefulWidget {
  final Map<String,dynamic> user;
  final Future<void> Function() onLogout;
  final ValueChanged<bool> onTheme;
  final bool dark;
  final ValueChanged<Map<String,dynamic>> onUserChanged;
  const HomeShell({super.key,required this.user,required this.onLogout,required this.onTheme,required this.dark,required this.onUserChanged});
  @override State<HomeShell> createState()=>_HomeShellState();
}
class _HomeShellState extends State<HomeShell> {
  int index=0;
  late Map<String,dynamic> user=widget.user;
  final GlobalKey<_VideoPageState> videoKey=GlobalKey<_VideoPageState>();
  bool announcementChecked=false;
  @override void didChangeDependencies(){super.didChangeDependencies();if(!announcementChecked){announcementChecked=true;WidgetsBinding.instance.addPostFrameCallback((_)=>_checkAnnouncement());}}
  Future<void> _checkAnnouncement() async {try{final info=await PackageInfo.fromPlatform();final build=int.tryParse(info.buildNumber)??0;final result=await Api.latestAppUpdate(build:build);final item=result['announcement'];if(item is Map&&mounted){await showDialog<void>(context:context,builder:(ctx)=>AlertDialog(title:Text((item['title']??'اطلاعیه').toString()),content:SingleChildScrollView(child:Text((item['body']??'').toString())),actions:[FilledButton(onPressed:()=>Navigator.pop(ctx),child:const Text('تأیید'))]));}}catch(_){}}
  @override Widget build(BuildContext context) {
    final pages=[
      MenuPage(user:user),
      VideoPage(key:videoKey,user:user,tabActive:index==1),
      ProfilePage(user:user,onLogout:widget.onLogout,onTheme:widget.onTheme,dark:widget.dark,onUserChanged:(u){setState(()=>user=u);widget.onUserChanged(u);},onDataSaverChanged:(v)=>videoKey.currentState?.applyDataSaver(v)),
    ];
    return Scaffold(body:SafeArea(child:IndexedStack(index:index,children:pages)),bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(i)=>setState(()=>index=i),destinations:const [NavigationDestination(icon:Icon(Icons.sports_soccer_outlined),selectedIcon:Icon(Icons.sports_soccer),label:'منو'),NavigationDestination(icon:Icon(Icons.play_circle_outline),selectedIcon:Icon(Icons.play_circle),label:'ای‌فوتبالینو'),NavigationDestination(icon:Icon(Icons.person_outline),selectedIcon:Icon(Icons.person),label:'پروفایل')]));
  }
}

class MenuPage extends StatefulWidget{final Map<String,dynamic> user;const MenuPage({super.key,required this.user});@override State<MenuPage> createState()=>_MenuPageState();}
class _MenuPageState extends State<MenuPage> {
  final q = TextEditingController();
  bool busy = false;
  List players = [];
  String? error;

  Future<void> search() async {
    if (q.text.trim().isEmpty) return;
    setState(() { busy = true; error = null; });
    try {
      final d = await Api.request('GET', '/api/v1/players', query: {'q': q.text.trim(), 'limit': '30'});
      if (mounted) setState(() => players = List.from(d['players'] ?? []));
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => CustomScrollView(slivers: [
    SliverAppBar(
      floating: true,
      title: const Text('EF Persian'),
      actions: [
        IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SocialSearchPage(viewerRole: (widget.user['role'] ?? 'user').toString()))), icon: const Icon(Icons.search), tooltip: 'جست‌وجوی اجتماعی'),
        IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PacksPage())), icon: const Icon(Icons.inventory_2_outlined), tooltip: 'پک‌ها'),
      ],
    ),
    SliverToBoxAdapter(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('جست‌وجوی بازیکن', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        TextField(controller: q, onSubmitted: (_) => search(), decoration: InputDecoration(
          hintText: 'نام بازیکن، باشگاه یا کشور',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(onPressed: search, icon: const Icon(Icons.arrow_forward)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        )),
        if (busy) const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())),
        if (error != null) Padding(padding: const EdgeInsets.only(top: 14), child: Text('خطا: $error', style: const TextStyle(color: Colors.orange))),
        ...players.map((p) => Card(child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(p['name']?.toString() ?? 'بازیکن'),
          subtitle: Text([p['position'], p['club'], p['country']].where((e) => e != null && e.toString().isNotEmpty).join(' • ')),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(id: p['id'].toString()))),
        ))),
      ]),
    )),
    SliverToBoxAdapter(child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(spacing: 10, runSpacing: 10, children: [
        _feature(Icons.compare_arrows, 'مقایسه بازیکنان', 'به‌زودی با API مقایسه'),
        _feature(Icons.query_stats, 'آمار بازیکنان', 'جست‌وجو و جزئیات'),
        _feature(Icons.favorite_outline, 'علاقه‌مندی‌ها', 'در نسخه بعدی'),
        _feature(Icons.style, 'کارت‌های بازیکن', 'از صفحه بازیکن'),
      ]),
    )),
  ]);

  Widget _feature(IconData icon, String title, String sub) => SizedBox(
    width: (MediaQuery.of(context).size.width - 42) / 2,
    child: Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Icon(icon, color: cyan, size: 27), const SizedBox(height: 10), Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), Text(sub, style: Theme.of(context).textTheme.bodySmall)],
    ))),
  );
}


class SocialSearchPage extends StatefulWidget { final String viewerRole; const SocialSearchPage({super.key, this.viewerRole='user'}); @override State<SocialSearchPage> createState()=>_SocialSearchPageState(); }
class _SocialSearchPageState extends State<SocialSearchPage> {
  final q=TextEditingController(); bool busy=false,hasSearched=false; String? error; List users=[],videos=[];
  @override void dispose(){q.dispose();super.dispose();}
  Future<void> search() async {
    final value=q.text.trim(); if(value.length<2){setState(()=>error='حداقل دو حرف وارد کن.');return;}
    FocusScope.of(context).unfocus();
    setState((){busy=true;hasSearched=true;error=null;users=[];videos=[];});
    try { final d=await Api.socialSearch(value); if(mounted)setState((){users=List.from(d['users']??[]);videos=List.from(d['videos']??[]);}); }
    catch(e) { if(mounted)setState(()=>error=e.toString()); }
    finally { if(mounted)setState(()=>busy=false); }
  }
  Widget _sectionTitle(String title,int count)=>Padding(padding:const EdgeInsets.only(top:20,bottom:9),child:Row(children:[Text(title,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(width:8),Text('$count',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant))]));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('جست‌وجوی اجتماعی')),
    body:ListView(padding:const EdgeInsets.fromLTRB(16,8,16,24),children:[
      TextField(controller:q,textInputAction:TextInputAction.search,onSubmitted:(_)=>search(),decoration:InputDecoration(hintText:'نام کاربری یا عنوان ویدیو',prefixIcon:const Icon(Icons.search),suffixIcon:IconButton(tooltip:'پاک کردن',onPressed:(){q.clear();setState((){users=[];videos=[];error=null;hasSearched=false;});},icon:const Icon(Icons.close)),border:OutlineInputBorder(borderRadius:BorderRadius.circular(15)))),
      const SizedBox(height:10),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:busy?null:search,icon:const Icon(Icons.search),label:const Text('جست‌وجو'))),
      if(busy)const Padding(padding:EdgeInsets.all(28),child:Center(child:CircularProgressIndicator())),
      if(error!=null)Padding(padding:const EdgeInsets.all(14),child:Text(error!,textAlign:TextAlign.center,style:TextStyle(color:Theme.of(context).colorScheme.error))),
      if(!busy&&hasSearched&&error==null&&users.isEmpty&&videos.isEmpty)const Padding(padding:EdgeInsets.all(28),child:Column(children:[Icon(Icons.search_off,size:42),SizedBox(height:8),Text('نتیجه‌ای پیدا نشد.') ])),
      if(users.isNotEmpty)...[
        _sectionTitle('کاربران',users.length),
        ...users.map((u){final avatar=(u['avatar_url']??u['avatarUrl']??'').toString();final username=(u['username']??'').toString();final name=(u['display_name']??u['displayName']??username??'کاربر').toString();return Card(clipBehavior:Clip.antiAlias,child:ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:14,vertical:5),leading:CircleAvatar(radius:24,backgroundImage:avatar.isNotEmpty?NetworkImage(avatar):null,child:avatar.isEmpty?const Icon(Icons.person_outline):null),title:Row(children:[if(u['is_verified']==1||u['isVerified']==true)Padding(padding:const EdgeInsets.only(right:6),child:Image.asset('assets/icons/verified_badge.png',width:23,height:23)),Flexible(child:Text(name,style:const TextStyle(fontWeight:FontWeight.w600),overflow:TextOverflow.ellipsis))]),subtitle:Text('@$username'),trailing:const Icon(Icons.chevron_left),onTap:username.isEmpty?null:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>PublicProfilePage(username:username, viewerRole:widget.viewerRole)))));})
      ],
      if(videos.isNotEmpty)...[
        _sectionTitle('ویدیوها',videos.length),
        ...videos.map((v){final title=(v['title']??'').toString().trim();final username=(v['username']??'').toString();final thumb=(v['thumbnail_url']??'').toString();return Card(clipBehavior:Clip.antiAlias,child:ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:5),leading:ClipRRect(borderRadius:BorderRadius.circular(8),child:SizedBox(width:54,height:64,child:thumb.isEmpty?Container(color:Theme.of(context).colorScheme.surfaceContainerHighest,child:const Icon(Icons.play_circle_outline)):Image.network(thumb,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(color:Theme.of(context).colorScheme.surfaceContainerHighest,child:const Icon(Icons.play_circle_outline))))),title:Text(title.isEmpty?'ویدیو':title,maxLines:2,overflow:TextOverflow.ellipsis),subtitle:Text('@$username'),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.visibility_outlined,size:17),Text('${v['views_count']??0}',style:Theme.of(context).textTheme.labelSmall)]),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>VideoGalleryPage(videos:videos.map((x)=>Map<String,dynamic>.from(x)).toList(),initialIndex:videos.indexOf(v),onChanged:search)))));})
      ]
    ])
  );
}

class NotificationsPage extends StatefulWidget { final String viewerRole; const NotificationsPage({super.key, this.viewerRole='user'}); @override State<NotificationsPage> createState()=>_NotificationsPageState(); }
class _NotificationsPageState extends State<NotificationsPage> {
  bool loading=true,markingRead=false; String? error; List items=[];
  @override void initState(){super.initState();load();}
  Future<void> load() async {
    if(mounted)setState((){loading=true;error=null;});
    try{
      final d=await Api.notifications();
      final all=List.from(d['notifications']??[]);
      // Keep every supported event: video likes, new followers, and the user's own verification.
      final visible=all.where((n){final t=(n['type']??n['event_type']??'').toString().toLowerCase();return t.contains('like')||t.contains('heart')||t=='follow'||t=='verified';}).take(15).toList();
      if(mounted)setState(()=>items=visible);
      await Api.markNotificationsRead();
    }catch(e){if(mounted)setState(()=>error=e.toString());}
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('اعلان‌ها'),actions:[IconButton(onPressed:loading?null:load,icon:const Icon(Icons.refresh),tooltip:'به‌روزرسانی')]),
    body:loading?const Center(child:CircularProgressIndicator()):
      error!=null?Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.notifications_off_outlined,size:42),const SizedBox(height:12),Text('دریافت اعلان‌ها ممکن نشد.\\n$error',textAlign:TextAlign.center),const SizedBox(height:12),FilledButton.icon(onPressed:load,icon:const Icon(Icons.refresh),label:const Text('تلاش دوباره'))]))):
      items.isEmpty?Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.notifications_none,size:54,color:Theme.of(context).colorScheme.outline),const SizedBox(height:12),const Text('فعلاً اعلانی نداری.'),const SizedBox(height:5),Text('اعلان‌های لایک، دنبال‌کردن و تأیید رسمی اینجا نمایش داده می‌شوند.',textAlign:TextAlign.center,style:Theme.of(context).textTheme.bodySmall)]))):
      RefreshIndicator(onRefresh:load,child:ListView.separated(padding:const EdgeInsets.symmetric(vertical:8),itemCount:items.length,separatorBuilder:(_,__)=>const Divider(height:1,indent:72),itemBuilder:(context,i){
        final n=items[i];final actor=(n['username']??n['actor_username']??n['from_username']??'').toString();final name=(n['display_name']??n['actor_display_name']??n['from_display_name']??actor).toString();final avatar=(n['avatar_url']??n['actor_avatar_url']??'').toString();final message=(n['message']??(name.isNotEmpty?'$name ویدیوت را پسندید.':'ویدیوت پسندیده شد.')).toString();final videoTitle=(n['video_title']??n['title']??'').toString();final eventType=(n['type']??'like').toString();final eventIcon=eventType=='follow'?Icons.person_add_alt_1:eventType=='verified'?Icons.verified:Icons.favorite;
        return ListTile(minVerticalPadding:10,leading:CircleAvatar(backgroundImage:avatar.isNotEmpty?NetworkImage(avatar):null,child:avatar.isEmpty?Icon(eventIcon,color:eventType=='like'?Colors.pink:cyan):null),title:Text(message,maxLines:2,overflow:TextOverflow.ellipsis),subtitle:Text(videoTitle.isNotEmpty?'ویدیو: $videoTitle':''),trailing:const Icon(Icons.notifications_active_outlined,size:20),onTap:actor.isEmpty?null:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>PublicProfilePage(username:actor, viewerRole:widget.viewerRole))));
      }))
  );
}
class PlayerPage extends StatefulWidget{final String id;const PlayerPage({super.key,required this.id});@override State<PlayerPage> createState()=>_PlayerPageState();}
class _PlayerPageState extends State<PlayerPage>{Map<String,dynamic>? data;String? error;@override void initState(){super.initState();load();}Future<void> load()async{try{final d=await Api.request('GET','/api/v1/players/${widget.id}');setState(()=>data=Map<String,dynamic>.from(d));}catch(e){setState(()=>error=e.toString());}}@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('اطلاعات بازیکن')),body:data==null?Center(child:error==null?const CircularProgressIndicator():Padding(padding:const EdgeInsets.all(20),child:Text('اطلاعات بازیکن از سرور دریافت نشد: $error'))):ListView(padding:const EdgeInsets.all(16),children:[Text(data!['player']['name'].toString(),style:Theme.of(context).textTheme.headlineMedium),Text([data!['player']['position'],data!['player']['club'],data!['player']['country']].where((e)=>e!=null).join(' • ')),const SizedBox(height:20),const Text('کارت‌ها',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),...(data!['cards'] as List).map((c)=>Card(child:ListTile(title:Text(c['card_name']??'کارت'),subtitle:Text(c['card_type']??''),trailing:Text(c['overall_rating']?.toString()??'-')))),const SizedBox(height:20),const Text('آمار',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),...(data!['stats'] as List).map((s)=>ListTile(title:Text(s['stat_key'].toString()),trailing:Text(s['stat_value'].toString())))]));}

class PacksPage extends StatefulWidget{const PacksPage({super.key});@override State<PacksPage> createState()=>_PacksPageState();}
class _PacksPageState extends State<PacksPage>{List packs=[];String? error;@override void initState(){super.initState();Api.request('GET','/api/v1/packs').then((d)=>setState(()=>packs=List.from(d['packs']??[]))).catchError((e)=>setState(()=>error=e.toString()));}@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('پک‌ها')),body:error!=null?Center(child:Text('دریافت پک‌ها ناموفق بود: $error')):ListView(children:packs.map((p)=>ListTile(leading:const Icon(Icons.inventory_2),title:Text(p['name']??''))).toList()));}

class VideoPage extends StatefulWidget{final Map<String,dynamic> user;final bool tabActive;const VideoPage({super.key,required this.user,required this.tabActive});@override State<VideoPage> createState()=>_VideoPageState();}
class _VideoPageState extends State<VideoPage>{bool following=false,loading=true,uploading=false,dataSaver=false,hasUnread=false;List videos=[];String? error;final picker=ImagePicker();final PageController pager=PageController();int activeIndex=0;@override void initState(){super.initState();_loadPrefs();load();_loadUnread();}Future<void> _loadUnread()async{try{final d=await Api.notifications();if(mounted)setState(()=>hasUnread=(d['unread_count']??0)>0);}catch(_){}}Future<void> _loadPrefs()async{final p=await SharedPreferences.getInstance();if(mounted)setState(()=>dataSaver=p.getBool('data_saver')??false);}Future<void> applyDataSaver(bool value)async{final p=await SharedPreferences.getInstance();await p.setBool('data_saver',value);if(mounted)setState(()=>dataSaver=value);}
Future<void> load()async{if(mounted)setState((){loading=true;error=null;});try{final d=await Api.feed(following:following);if(mounted)setState(()=>videos=List.from(d['videos']??[]));}catch(e){if(mounted)setState(()=>error=e.toString());}finally{if(mounted)setState(()=>loading=false);}}
@override void didUpdateWidget(covariant VideoPage oldWidget){super.didUpdateWidget(oldWidget);if((oldWidget.user['username']??'')!=(widget.user['username']??'')){load();}}
Future<void> upload()async{try{final x=await picker.pickVideo(source:ImageSource.gallery,maxDuration:const Duration(minutes:7,seconds:59));if(x==null)return;final file=File(x.path);final size=await file.length();if(size>15*1024*1024){_msg('حجم ویدیو نباید بیشتر از ۱۵ مگابایت باشد.');return;}final controller=VideoPlayerController.file(file);await controller.initialize();final duration=controller.value.duration.inMilliseconds/1000;await controller.dispose();if(duration>=480){_msg('مدت ویدیو باید کمتر از ۸ دقیقه باشد.');return;}final title=TextEditingController(),desc=TextEditingController();final accepted=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('اطلاعات ویدیو'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:title,decoration:const InputDecoration(labelText:'عنوان (حداکثر ۴۰ کاراکتر)'),maxLength:40),TextField(controller:desc,decoration:const InputDecoration(labelText:'توضیحات (حداکثر ۱۰۰ کاراکتر)'),maxLength:100)]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('انتشار'))]));if(accepted!=true)return;if(title.text.trim().length>40||desc.text.trim().length>100){_msg('عنوان حداکثر ۴۰ و توضیحات حداکثر ۱۰۰ کاراکتر است.');return;}setState(()=>uploading=true);final auth=await Api.uploadAuth();final req=http.MultipartRequest('POST',Uri.parse('https://upload.imagekit.io/api/v1/files/upload'));req.fields.addAll({'fileName':x.name,'publicKey':auth['publicKey'].toString(),'token':auth['token'].toString(),'expire':auth['expire'].toString(),'signature':auth['signature'].toString(),'useUniqueFileName':'true','folder':'/ef-persian/videos'});req.files.add(await http.MultipartFile.fromPath('file',x.path));final streamed=await req.send().timeout(const Duration(minutes:4));final response=await http.Response.fromStream(streamed);if(response.statusCode<200||response.statusCode>=300)throw ApiException('آپلود ImageKit ناموفق بود: ${response.body}');final uploaded=Map<String,dynamic>.from(jsonDecode(response.body));await Api.publishVideo(fileId:uploaded['fileId'].toString(),url:uploaded['url'].toString(),mime:'video/${x.name.toLowerCase().endsWith('.mov')?'quicktime':'mp4'}',size:size,duration:duration,title:title.text,description:desc.text);_msg('ویدیو با موفقیت منتشر شد.');await load();}catch(e){_msg(e.toString());}finally{if(mounted)setState(()=>uploading=false);}}
void _msg(String s)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));
@override
Widget build(BuildContext context) {
  return Stack(children: [
    Positioned.fill(
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('خطا در دریافت ویدیوها: $error')))
              : videos.isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.fromLTRB(28, 110, 28, 28), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.video_library_outlined, color: Colors.white70, size: 58), const SizedBox(height: 16), const Text('هنوز ویدیویی منتشر نشده است.', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)), const SizedBox(height: 8), const Text('اولین ویدیوی ای‌فوتبالینو را منتشر کن.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)), const SizedBox(height: 18), FilledButton.icon(onPressed: uploading ? null : upload, icon: const Icon(Icons.add), label: const Text('انتشار اولین ویدیو'))])))
                  : PageView.builder(
                      controller: pager,
                      scrollDirection: Axis.vertical,
                      itemCount: videos.length,
                      onPageChanged: (i) => setState(() => activeIndex = i),
                      itemBuilder: (ctx, i) => _FullScreenVideo(
                        key: ValueKey(videos[i]['id']),
                        video: Map<String, dynamic>.from(videos[i]),
                        dataSaver: dataSaver,
                        active: widget.tabActive && i == activeIndex,
                        userId: widget.user['id']?.toString(),
                        isAdmin: widget.user['role']=='admin',
                        onChanged: load,
                      ),
                    ),
    ),
    Positioned(
      top: 8,
      left: 10,
      right: 10,
      child: Row(children: [
          const Expanded(child: Text('ای‌فوتبالینو', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Colors.white, shadows: [Shadow(blurRadius: 5, color: Colors.black)]))),
          IconButton(
            tooltip: 'جست‌وجو',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SocialSearchPage(viewerRole: (widget.user['role'] ?? 'user').toString()))),
            icon: const Icon(Icons.search, color: Colors.white),
          ),
          IconButton(
            tooltip: 'اعلان‌ها',
            onPressed: () async {
              setState(() => hasUnread = false);
              await Navigator.push(context, MaterialPageRoute(builder: (_) => NotificationsPage(viewerRole: (widget.user['role'] ?? 'user').toString())));
              _loadUnread();
            },
            icon: Stack(clipBehavior: Clip.none, children: [
              const Icon(Icons.notifications_none, color: Colors.white),
              if (hasUnread) const Positioned(right: -1, top: -1, child: CircleAvatar(radius: 4, backgroundColor: Color(0xFF2F80FF))),
            ]),
          ),
          IconButton(
            tooltip: dataSaver ? 'صرفه‌جویی اینترنت روشن' : 'صرفه‌جویی اینترنت خاموش',
            onPressed: () => applyDataSaver(!dataSaver),
            icon: Icon(dataSaver ? Icons.data_saver_on : Icons.data_saver_off, color: Colors.white),
          ),
          IconButton(
            tooltip: 'انتشار ویدیو',
            onPressed: uploading ? null : upload,
            icon: uploading ? const SizedBox(width: 19, height: 19, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.add_box_outlined, color: Colors.white),
          ),
        ]),
    ),
    Positioned(
      top: 58,
      left: 12,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _FeedFilterChip(label: 'برای همه', selected: !following, onTap: () { if (following) { setState(() => following = false); load(); } }),
        const SizedBox(width: 8),
        _FeedFilterChip(label: 'دنبال‌شده‌ها', selected: following, onTap: () { if (!following) { setState(() => following = true); load(); } }),
      ]),
    ),
  ]);
}
}

class _FeedFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FeedFilterChip({required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: selected ? Theme.of(context).colorScheme.primary : Colors.black.withValues(alpha: .42),
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text(label, style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: selected ? FontWeight.bold : FontWeight.w500)),
      ),
    ),
  );
}

class _FullScreenVideo extends StatefulWidget{final Map<String,dynamic> video;final bool dataSaver,active,isAdmin;final String? userId;final VoidCallback onChanged;const _FullScreenVideo({super.key,required this.video,required this.dataSaver,required this.active,required this.onChanged,required this.userId,required this.isAdmin});@override State<_FullScreenVideo> createState()=>_FullScreenVideoState();}
class _FullScreenVideoState extends State<_FullScreenVideo> with RouteAware{VideoPlayerController? c;bool liked=false,showPlay=true,busy=false,initializing=false;DateTime? lastTap;@override void initState(){super.initState();liked=widget.video['liked_by_me']==1||widget.video['liked_by_me']==true;_init();}Future<void> _init()async{if((!widget.active&&widget.dataSaver)||initializing||c!=null)return;initializing=true;try{final controller=VideoPlayerController.networkUrl(Uri.parse(widget.video['video_url'].toString()));c=controller;await controller.initialize();await controller.setLooping(true);if(!mounted){await controller.dispose();return;}if(widget.dataSaver&&!widget.active){await controller.dispose();c=null;return;}setState((){});if(widget.active){await controller.play();Api.view(widget.video['id'].toString()).catchError((_){ });}Future.delayed(const Duration(seconds:1),(){if(mounted&&c!=null&&c!.value.isInitialized&&c!.value.isPlaying)setState(()=>showPlay=false);});}catch(_){if(mounted)setState(()=>showPlay=true);}finally{initializing=false;}}@override void didChangeDependencies(){super.didChangeDependencies();final route=ModalRoute.of(context);if(route is ModalRoute<dynamic>)appRouteObserver.subscribe(this,route);}@override void didPushNext(){_pauseForCoveredRoute();}@override void didPopNext(){if(mounted)setState(()=>showPlay=true);}@override void dispose(){appRouteObserver.unsubscribe(this);c?.dispose();super.dispose();}Future<void> _pauseForCoveredRoute()async{final controller=c;if(controller!=null&&controller.value.isInitialized&&controller.value.isPlaying){await controller.pause();if(mounted)setState(()=>showPlay=true);}}Future<void> _syncActive()async{if(!widget.active&&widget.dataSaver){final old=c;c=null;if(old!=null){try{await old.pause();}catch(_){}await old.dispose();}if(mounted)setState(()=>showPlay=true);return;}if(c==null){if(widget.active||!widget.dataSaver)await _init();return;}if(!c!.value.isInitialized)return;if(widget.active){if(!c!.value.isPlaying)await c!.play();}else{if(c!.value.isPlaying)await c!.pause();}}@override void didUpdateWidget(covariant _FullScreenVideo oldWidget){super.didUpdateWidget(oldWidget);if(oldWidget.active!=widget.active||oldWidget.dataSaver!=widget.dataSaver)_syncActive();}Future<void> _openUserProfile()async{await _pauseForCoveredRoute();if(!mounted)return;await Navigator.push(context,MaterialPageRoute(builder:(_)=>PublicProfilePage(username:(widget.video['username']??'').toString(),viewerRole:widget.isAdmin?'admin':'user')));if(mounted)setState(()=>showPlay=true);}
Future<void> _like()async{if(busy)return;final wasLiked=liked;setState(()=>busy=true);try{await Api.like(widget.video['id'].toString());if(mounted)setState(() {liked=!wasLiked;final count=(widget.video['likes_count'] as num?)?.toInt()??0;widget.video['likes_count']=count+(wasLiked?-1:1);});}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}finally{if(mounted)setState(()=>busy=false);}}void _tap(){final now=DateTime.now();if(lastTap!=null&&now.difference(lastTap!)<const Duration(milliseconds:300)){_like();lastTap=null;return;}lastTap=now;Future.delayed(const Duration(milliseconds:310),(){if(!mounted||lastTap!=now)return;lastTap=null;if(c==null||!c!.value.isInitialized)return;if(c!.value.isPlaying){c!.pause();setState(()=>showPlay=true);}else{c!.play();setState(()=>showPlay=false);}});}
@override Widget build(BuildContext context){final v=widget.video;final controller=c;return GestureDetector(onTap:_tap,child:Container(color:Colors.black,child:Stack(fit:StackFit.expand,children:[if(controller!=null&&controller.value.isInitialized)Center(child:AspectRatio(aspectRatio:controller.value.aspectRatio,child:VideoPlayer(controller)))else const Center(child:CircularProgressIndicator(color:Colors.white)),DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.black.withValues(alpha: .48),Colors.transparent,Colors.transparent,Colors.black.withValues(alpha: .58)],stops:const [0,.22,.62,1]))),if(showPlay)const Center(child:Icon(Icons.play_circle_fill,size:70,color:Colors.white70)),Positioned(
  top:108,left:16,right:8,
  child:Row(children:[
    PopupMenuButton<String>(
      icon:const Icon(Icons.more_vert,color:Colors.white),
      onSelected:(action)async{
        if(action=='report'){
          try{await Api.report('video',v['id'].toString(),'inappropriate','گزارش از داخل فید');if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('گزارش ثبت شد.')));}
          catch(e){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
        }else if(action=='delete'){
          final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('حذف ویدیو'),content:const Text('از حذف این ویدیو مطمئنی؟'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('حذف'))]));
          if(yes==true){try{await Api.deleteVideo(v['id'].toString());if(context.mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ویدیو حذف شد.')));widget.onChanged();}}catch(e){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}}
        }
      },
      itemBuilder:(_){final canDelete=(v['user_id']??'').toString()==(widget.userId??'').toString()||widget.isAdmin;return [const PopupMenuItem(value:'report',child:Text('گزارش ویدیو')),if(canDelete)const PopupMenuItem(value:'delete',child:Text('حذف ویدیو'))];},
    ),
    Expanded(child:InkWell(
      onTap:_openUserProfile,
      child:Row(mainAxisAlignment:MainAxisAlignment.end,children:[
        CircleAvatar(radius:19,backgroundImage:(v['avatar_url']??'').toString().isNotEmpty?NetworkImage(v['avatar_url'].toString()):null,child:(v['avatar_url']??'').toString().isEmpty?const Icon(Icons.person):null),
        const SizedBox(width:9),
        Flexible(child:Column(crossAxisAlignment:CrossAxisAlignment.end,children:[
          Row(mainAxisSize:MainAxisSize.min,children:[
            if(v['is_verified']==1||v['isVerified']==true)Padding(padding:const EdgeInsets.only(left:5),child:Image.asset('assets/icons/verified_badge.png',width:20,height:20)),
            Flexible(child:Text(v['display_name']??v['username']??'کاربر',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))),
          ]),
          Text('@${v['username']??''}',style:const TextStyle(color:Colors.white70,fontSize:12)),
        ])),
      ])),
    ),
  ]),
),
Positioned(left:14,bottom:145,child:InkWell(onTap:_like,child:Column(children:[Icon(liked?Icons.favorite:Icons.favorite_border,color:liked?Colors.red:Colors.white,size:31),Text('${v['likes_count']??0}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))]))),Positioned(left:14,bottom:95,child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.visibility_outlined,color:Colors.white,size:20),const SizedBox(width:5),Text('${v['views_count']??0}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))])),if((v['title']??'').toString().isNotEmpty||(v['description']??'').toString().isNotEmpty)Positioned(left:16,right:66,bottom:95,child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[if((v['title']??'').toString().isNotEmpty)Text(v['title'].toString(),maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:16)),if((v['description']??'').toString().isNotEmpty)Text(v['description'].toString(),maxLines:3,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:13))])),if(widget.dataSaver)const Positioned(right:12,top:190,child:Icon(Icons.data_saver_on,color:Colors.white70,size:19))])));}}

class VideoCard extends StatelessWidget{final Map<String,dynamic> video;final VoidCallback onChanged;const VideoCard({super.key,required this.video,required this.onChanged});@override Widget build(BuildContext context){final v=video;return SizedBox(width:MediaQuery.of(context).size.width,child:Column(mainAxisSize:MainAxisSize.min,children:[ListTile(title:Text(v['display_name']??v['username']??'کاربر'),subtitle:Text(v['title']??'')),AspectRatio(aspectRatio:16/9,child:VideoPlayerTile(url:v['video_url'].toString(),onPlay:()=>Api.view(v['id'].toString()).catchError((_){ }))),TextButton.icon(onPressed:()async{try{await Api.like(v['id'].toString());onChanged();}catch(_){}},icon:const Icon(Icons.favorite_border),label:Text('${v['likes_count']??0}'))]));}}


class VideoGalleryPage extends StatefulWidget {
  final List<Map<String,dynamic>> videos;
  final int initialIndex;
  final Future<void> Function()? onChanged;
  final String? userId;
  final bool isAdmin;
  const VideoGalleryPage({super.key,required this.videos,this.initialIndex=0,this.onChanged,this.userId,this.isAdmin=false});
  @override State<VideoGalleryPage> createState()=>_VideoGalleryPageState();
}
class _VideoGalleryPageState extends State<VideoGalleryPage> {
  late final PageController pager;
  late int activeIndex;
  @override void initState(){super.initState();activeIndex=widget.initialIndex.clamp(0,widget.videos.isEmpty?0:widget.videos.length-1);pager=PageController(initialPage:activeIndex);}
  Future<void> _refresh() async { await widget.onChanged?.call(); }
  @override void dispose(){pager.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    if(widget.videos.isEmpty)return const Scaffold(body:Center(child:Text('ویدیویی برای نمایش وجود ندارد.')));
    return Scaffold(
      backgroundColor:Colors.black,
      body:Stack(children:[
        PageView.builder(
          controller:pager,
          scrollDirection:Axis.vertical,
          itemCount:widget.videos.length,
          onPageChanged:(i)=>setState(()=>activeIndex=i),
          itemBuilder:(ctx,i)=>_FullScreenVideo(
            key:ValueKey('gallery-${widget.videos[i]['id']}'),
            video:widget.videos[i],
            dataSaver:false,
            active:i==activeIndex,
            userId:widget.userId,
            isAdmin:widget.isAdmin,
            onChanged:_refresh,
          ),
        ),
        Positioned(
          top:MediaQuery.of(context).padding.top+5,
          left:8,
          child:IconButton(
            tooltip:'بازگشت',
            onPressed:()=>Navigator.pop(context),
            icon:const Icon(Icons.arrow_back,color:Colors.white),
          ),
        ),
        Positioned(
          top:MediaQuery.of(context).padding.top+12,
          right:16,
          child:Text('${activeIndex+1} / ${widget.videos.length}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w600,shadows:[Shadow(blurRadius:5,color:Colors.black)])),
        ),
      ]),
    );
  }
}

class PublicProfilePage extends StatefulWidget {
  final String username;
  final String viewerRole;
  const PublicProfilePage({super.key, required this.username, this.viewerRole='user'});
  @override State<PublicProfilePage> createState() => _PublicProfilePageState();
}

class _PublicProfilePageState extends State<PublicProfilePage> {
  Map<String,dynamic>? profile;
  List videos=[];
  bool loading=true, following=false, busy=false;
  String? error;
  @override void initState(){super.initState(); load();}
  Future<void> load() async {
    setState((){loading=true;error=null;});
    try {
      final p=await Api.profile(widget.username);
      final f=await Api.feed();
      final raw=Map<String,dynamic>.from(p['profile']??{});
      final all=List.from(f['videos']??[]);
      final own=all.where((v)=>(v['username']??'').toString().toLowerCase()==widget.username.toLowerCase()).toList();
      if(mounted)setState((){profile=raw;following=raw['isFollowing']==true||raw['is_following']==true||raw['isFollowing']==1;});
      if(mounted)setState(()=>videos=own);
    } catch(e) { if(mounted)setState(()=>error=e.toString()); }
    finally {if(mounted)setState(()=>loading=false);}
  }
  Future<void> toggleFollow() async {
    final p=profile;if(p==null||busy)return;
    setState(()=>busy=true);
    try { await Api.follow(p['id'].toString(),!following); if(mounted)setState(()=>following=!following); }
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> _reportAdminAccount() async {
    const reasons = {'fake_account':'گزارش حساب جعلی','fraud':'گزارش کلاهبرداری','sexual_content':'گزارش محتوای غیراخلاقی'};
    final reason = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('گزینه موردنظر را انتخاب کنید'),
      content: Column(mainAxisSize: MainAxisSize.min, children: reasons.entries.map((e) => ListTile(title: Text(e.value), onTap: () => Navigator.pop(ctx, e.key))).toList()),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('انصراف'))],
    ));
    if (reason == null || !mounted) return;
    final idController = TextEditingController();
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('آیدی کاربری'),
      content: TextField(controller: idController, autofocus: true, decoration: const InputDecoration(labelText: 'آیدی کاربری حساب مورد گزارش', prefixText: '@')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ارسال گزارش'))],
    ));
    final targetId = idController.text.trim(); idController.dispose();
    if (confirmed != true) return;
    if (targetId.replaceFirst(RegExp(r'^@'), '').length < 3 || !RegExp(r'^@?[A-Za-z0-9_]{3,24}$').hasMatch(targetId)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('آیدی کاربری معتبر وارد کن.'))); return;
    }
    try { await Api.reportAccount(targetId, reason); if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('گزارش حساب ارسال شد.'))); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
  }
  @override Widget build(BuildContext context){
    final p=profile;
    if(loading)return const Scaffold(body:Center(child:CircularProgressIndicator()));
    if(error!=null||p==null)return Scaffold(appBar:AppBar(),body:Center(child:Text(error??'کاربر پیدا نشد.')));
    final name=(p['display_name']??p['username']??'کاربر').toString();
    final avatar=(p['avatar_url']??'').toString();
    final verified=p['isVerified']==true||p['is_verified']==1;
    return Scaffold(appBar:AppBar(title:Text('@${p['username']}')),body:RefreshIndicator(onRefresh:load,child:CustomScrollView(slivers:[
      SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[
        CircleAvatar(radius:43,backgroundImage:avatar.isNotEmpty?NetworkImage(avatar):null,child:avatar.isEmpty?Text(name.characters.first,style:const TextStyle(fontSize:28)):null),
        const SizedBox(height:10),Row(mainAxisAlignment:MainAxisAlignment.center,children:[if(verified)Padding(padding:const EdgeInsets.only(right:6),child:Image.asset('assets/icons/verified_badge.png',width:25,height:25)),Text(name,style:const TextStyle(fontSize:21,fontWeight:FontWeight.bold))]),
        Text('@${p['username']}'),if((p['bio']??'').toString().isNotEmpty)Padding(padding:const EdgeInsets.only(top:8),child:Text(p['bio'].toString(),textAlign:TextAlign.center)),
        const SizedBox(height:14),Row(mainAxisAlignment:MainAxisAlignment.center,children:[_profileStat('ویدیو',videos.length),const SizedBox(width:28),_profileStat('دنبال‌کننده',p['followers_count']??0),const SizedBox(width:28),_profileStat('دنبال‌شونده',p['following_count']??0)]),
        const SizedBox(height:14),Row(mainAxisAlignment:MainAxisAlignment.center,children:[SizedBox(width:190,child:FilledButton(style:FilledButton.styleFrom(backgroundColor:following?const Color(0xFFB7E4C7):Colors.grey.shade500,foregroundColor:following?const Color(0xFF174D2B):Colors.white),onPressed:busy?null:toggleFollow,child:Text(busy?'...':following?'دنبال می‌کنم':'دنبال کردن'))),if(widget.viewerRole!='admin'&&((p['role']??'')=='admin'||(p['username']??'').toString().toLowerCase()=='reports'))... [const SizedBox(width:9),SizedBox(width:52,height:48,child:FilledButton(style:FilledButton.styleFrom(backgroundColor:Colors.red),onPressed:_reportAdminAccount,child:const Icon(Icons.flag_outlined,color:Colors.white)))]] )
      ]))),
      SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(16,4,16,10),child:Text('ویدیوها',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)))),
      if(videos.isEmpty)const SliverToBoxAdapter(child:Padding(padding:EdgeInsets.all(28),child:Center(child:Text('ویدیویی برای نمایش پیدا نشد.'))))
      else SliverPadding(padding:const EdgeInsets.symmetric(horizontal:8),sliver:SliverGrid(delegate:SliverChildBuilderDelegate((ctx,i){final v=Map<String,dynamic>.from(videos[i]);final thumb=(v['thumbnail_url']??'').toString();return InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>VideoGalleryPage(videos:videos.map((x)=>Map<String,dynamic>.from(x)).toList(),initialIndex:i,onChanged:load))),child:ClipRRect(borderRadius:BorderRadius.circular(10),child:Stack(fit:StackFit.expand,children:[if(thumb.isNotEmpty)Image.network(thumb,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(color:Theme.of(context).colorScheme.surfaceContainerHighest,child:const Icon(Icons.play_circle))),if(thumb.isEmpty)Container(color:Theme.of(context).colorScheme.surfaceContainerHighest,child:const Icon(Icons.play_circle,size:38)),Positioned(bottom:6,right:7,child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.visibility_outlined,color:Colors.white,size:16),const SizedBox(width:4),Text('${v['views_count']??0}',style:const TextStyle(color:Colors.white,shadows:[Shadow(blurRadius:4)]))]))])));},childCount:videos.length),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,crossAxisSpacing:5,mainAxisSpacing:5,childAspectRatio:.72)))
    ])));
  }
}

Widget _profileStat(String label,dynamic value)=>Column(children:[Text('$value',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text(label,style:const TextStyle(fontSize:12))]);

class VideoPlayerTile extends StatefulWidget{final String url;final VoidCallback onPlay;const VideoPlayerTile({super.key,required this.url,required this.onPlay});@override State<VideoPlayerTile> createState()=>_VideoPlayerTileState();}
class _VideoPlayerTileState extends State<VideoPlayerTile> with RouteAware{VideoPlayerController? c;String? error;@override void initState(){super.initState();c=VideoPlayerController.networkUrl(Uri.parse(widget.url))..initialize().then((_){if(mounted)setState((){});}).catchError((e){if(mounted)setState(()=>error='پخش ویدیو ممکن نیست');});} @override void didChangeDependencies(){super.didChangeDependencies();final route=ModalRoute.of(context);if(route is ModalRoute<dynamic>)appRouteObserver.subscribe(this,route);}@override void didPushNext(){c?.pause();}@override void dispose(){appRouteObserver.unsubscribe(this);c?.dispose();super.dispose();}@override Widget build(BuildContext context){if(error!=null)return Center(child:Text(error!));if(c==null||!c!.value.isInitialized)return const Center(child:CircularProgressIndicator());return Stack(alignment:Alignment.center,children:[VideoPlayer(c!),IconButton.filled(onPressed:(){if(c!.value.isPlaying){c!.pause();}else{c!.play();widget.onPlay();}setState((){});},icon:Icon(c!.value.isPlaying?Icons.pause:Icons.play_arrow,size:32))]);}}

class ProfilePage extends StatefulWidget{final Map<String,dynamic> user;final Future<void> Function() onLogout;final ValueChanged<bool> onTheme;final bool dark;final ValueChanged<Map<String,dynamic>> onUserChanged;final ValueChanged<bool> onDataSaverChanged;const ProfilePage({super.key,required this.user,required this.onLogout,required this.onTheme,required this.dark,required this.onUserChanged,required this.onDataSaverChanged});@override State<ProfilePage> createState()=>_ProfilePageState();}
class _ProfilePageState extends State<ProfilePage>{
  late Map<String,dynamic> user=widget.user;
  bool dataSaver=false,loadingVideos=true,uploadingAvatar=false;
  int profileTab=0;
  int followersCount=0,followingCount=0;
  List ownVideos=[];
  final ImagePicker profilePicker=ImagePicker();
  @override void initState(){super.initState();_loadSettings();_loadOwnVideos();_loadProfileStats();}
  Future<void> _loadProfileStats() async {try{final d=await Api.profile((user['username']??'').toString());final p=Map<String,dynamic>.from(d['profile']??{});if(mounted)setState((){followersCount=int.tryParse('${p['followers_count']??0}')??0;followingCount=int.tryParse('${p['following_count']??0}')??0;});}catch(_){}}
  Future<void> _loadSettings()async{final prefs=await SharedPreferences.getInstance();if(mounted)setState(()=>dataSaver=prefs.getBool('data_saver')??false);}
  Future<void> _setDataSaver(bool value)async{final prefs=await SharedPreferences.getInstance();await prefs.setBool('data_saver',value);if(mounted)setState(()=>dataSaver=value);widget.onDataSaverChanged(value);}
  Future<void> _loadOwnVideos()async{try{final d=await Api.feed();final username=(user['username']??'').toString().toLowerCase();final list=List.from(d['videos']??[]).where((v)=>(v['username']??'').toString().toLowerCase()==username).toList();if(mounted)setState(()=>ownVideos=list);}catch(_){}finally{if(mounted)setState(()=>loadingVideos=false);}}
  Future<void> _pickAndUploadAvatar() async {
    if(uploadingAvatar)return;
    final picked=await profilePicker.pickImage(source:ImageSource.gallery,imageQuality:86,maxWidth:1200,maxHeight:1200);
    if(picked==null)return;
    setState(()=>uploadingAvatar=true);
    try{
      final auth=await Api.uploadAuth();
      final req=http.MultipartRequest('POST',Uri.parse('https://upload.imagekit.io/api/v1/files/upload'));
      req.fields.addAll({'fileName':picked.name,'publicKey':auth['publicKey'].toString(),'token':auth['token'].toString(),'expire':auth['expire'].toString(),'signature':auth['signature'].toString(),'useUniqueFileName':'true','folder':'/ef-persian/avatars'});
      req.files.add(await http.MultipartFile.fromPath('file',picked.path));
      final streamed=await req.send().timeout(const Duration(minutes:2));
      final response=await http.Response.fromStream(streamed);
      if(response.statusCode<200||response.statusCode>=300)throw ApiException('آپلود عکس پروفایل ناموفق بود: ${response.body}');
      final uploaded=Map<String,dynamic>.from(jsonDecode(response.body));
      final avatar=uploaded['url']?.toString()??'';
      if(avatar.isEmpty)throw ApiException('آدرس تصویر از ImageKit دریافت نشد.');
      await Api.updateProfile((user['displayName']??user['display_name']??'کاربر').toString(),(user['bio']??'').toString(),avatar);
      final fresh=await Api.me();
      if(mounted){setState(()=>user=Map<String,dynamic>.from(fresh['user']));widget.onUserChanged(user);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('عکس پروفایل به‌روزرسانی شد.')));}
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
    finally{if(mounted)setState(()=>uploadingAvatar=false);}
  }
  Future<void> _deleteOwnVideo(Map<String,dynamic> video)async{final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('حذف ویدیو'),content:const Text('از حذف این ویدیو مطمئنی؟'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('حذف'))]));if(yes!=true)return;try{await Api.deleteVideo(video['id'].toString());if(mounted){setState(()=>ownVideos.removeWhere((x)=>(x['id']??'').toString()==(video['id']??'').toString()));ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ویدیو حذف شد.')));}}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}}

  Widget _ownVideoGrid() {
    if (loadingVideos) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (ownVideos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: const [
            Icon(Icons.video_library_outlined, size: 42),
            SizedBox(height: 10),
            Text('هنوز ویدیویی منتشر نکرده‌ای.'),
          ],
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: ownVideos.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 3,
        mainAxisSpacing: 3,
        childAspectRatio: .78,
      ),
      itemBuilder: (ctx, i) {
        final v = Map<String, dynamic>.from(ownVideos[i]);
        final thumb = (v['thumbnail_url'] ?? '').toString();
        return InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VideoGalleryPage(
                videos: ownVideos.map((x) => Map<String, dynamic>.from(x)).toList(),
                initialIndex: i,
                onChanged: _loadOwnVideos,
                userId: user['id']?.toString(),
                isAdmin: user['role'] == 'admin',
              ),
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (thumb.isNotEmpty)
                Image.network(
                  thumb,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _videoPlaceholder(),
                )
              else
                _videoPlaceholder(),
              Positioned(
                top: 4,
                right: 4,
                child: PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.more_vert, color: Colors.white, size: 20),
                  onSelected: (action) {
                    if (action == 'delete') _deleteOwnVideo(v);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'delete', child: Text('حذف ویدیو')),
                  ],
                ),
              ),
              Positioned(
                bottom: 5,
                right: 6,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.visibility_outlined, color: Colors.white, size: 15),
                    const SizedBox(width: 3),
                    Text(
                      '${v['views_count'] ?? 0}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(blurRadius: 5, color: Colors.black)],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _videoPlaceholder() => Container(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: const Center(child: Icon(Icons.play_circle_outline, size: 34)),
  );

  @override
  Widget build(BuildContext context) {
    final admin = user['role'] == 'admin';
    final avatar = (user['avatarUrl'] ?? user['avatar_url'] ?? '').toString();
    final display = (user['displayName'] ?? user['display_name'] ?? 'کاربر').toString();
    final username = (user['username'] ?? '').toString();

    return RefreshIndicator(
      onRefresh: () async {
        await _loadOwnVideos();
        await _loadProfileStats();
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    username,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                if (!admin || username.toLowerCase() == 'reports') IconButton(
                  tooltip: 'بروزرسانی برنامه',
                  onPressed: _showAppUpdateDialog,
                  icon: const Icon(Icons.system_update_alt),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
            child: Row(
              children: [
                InkWell(
                  onTap: _pickAndUploadAvatar,
                  borderRadius: BorderRadius.circular(60),
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 43,
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        backgroundImage: avatar.isNotEmpty ? NetworkImage(avatar) : null,
                        child: uploadingAvatar
                            ? const CircularProgressIndicator()
                            : avatar.isEmpty
                                ? Text(display.isEmpty ? 'E' : display.characters.first,
                                    style: const TextStyle(fontSize: 28))
                                : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: const Icon(Icons.add, color: Colors.white, size: 17),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 22),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _profileStat('ویدیو', ownVideos.length),
                      _profileStat('دنبال‌کننده', followersCount),
                      _profileStat('دنبال‌شونده', followingCount),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (user['isVerified'] == true || user['is_verified'] == 1)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Image.asset('assets/icons/verified_badge.png',
                            width: 25, height: 25),
                      ),
                    Flexible(
                      child: Text(display,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ],
                ),
                if ((user['bio'] ?? '').toString().trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(user['bio'].toString()),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (!admin || username.toLowerCase() == 'reports') Expanded(
                      child: OutlinedButton(
                        onPressed: edit,
                        child: const Text('ویرایش پروفایل'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: username.isEmpty
                            ? null
                            : () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PublicProfilePage(username: username, viewerRole: user['role']?.toString() ?? 'user'),
                                  ),
                                ),
                        child: const Text('نمایش پروفایل'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => profileTab = 0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Column(
                      children: [
                        Icon(Icons.grid_on,
                            color: profileTab == 0
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).iconTheme.color),
                        const SizedBox(height: 4),
                        Text('ویدیوها',
                            style: TextStyle(
                              fontWeight: profileTab == 0 ? FontWeight.bold : FontWeight.normal,
                            )),
                        if (profileTab == 0)
                          Container(
                            height: 2,
                            margin: const EdgeInsets.only(top: 8),
                            color: Theme.of(context).colorScheme.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => profileTab = 1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Column(
                      children: [
                        Icon(Icons.settings_outlined,
                            color: profileTab == 1
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).iconTheme.color),
                        const SizedBox(height: 4),
                        Text('تنظیمات',
                            style: TextStyle(
                              fontWeight: profileTab == 1 ? FontWeight.bold : FontWeight.normal,
                            )),
                        if (profileTab == 1)
                          Container(
                            height: 2,
                            margin: const EdgeInsets.only(top: 8),
                            color: Theme.of(context).colorScheme.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (profileTab == 0) _ownVideoGrid(),
          if (profileTab == 1)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Card(
                    child: Column(
                      children: [
                        if (!admin || username.toLowerCase() == 'reports') ListTile(
                          leading: const Icon(Icons.edit_outlined),
                          title: const Text('ویرایش اطلاعات حریم خصوصی'),
                          subtitle: const Text('تغییر آیدی کاربری و رمز عبور'),
                          onTap: _editPrivacy,
                        ),
                        SwitchListTile(
                          secondary: const Icon(Icons.dark_mode_outlined),
                          title: const Text('تم تیره'),
                          value: widget.dark,
                          onChanged: widget.onTheme,
                        ),
                        SwitchListTile(
                          secondary: const Icon(Icons.data_saver_on_outlined),
                          title: const Text('صرفه‌جویی اینترنت'),
                          subtitle: const Text('فقط ویدیوی صفحهٔ فعال بارگذاری و پخش می‌شود.'),
                          value: dataSaver,
                          onChanged: _setDataSaver,
                        ),
                        const ListTile(
                          leading: Icon(Icons.info_outline),
                          title: Text('درباره EF Persian'),
                          subtitle: Text('نسخه 1.0.0'),
                        ),
                      ],
                    ),
                  ),
                  if (admin)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.admin_panel_settings),
                        title: const Text('پنل مدیریت'),
                        subtitle: const Text('گزارش‌ها، آمار و تیک آبی'),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => AdminPage(isRoot: username.toLowerCase() == 'reports')),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => widget.onLogout(),
                    icon: const Icon(Icons.logout),
                    label: const Text('خروج از حساب'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _editPrivacy() async {
    if (user['role'] == 'admin' && (user['username'] ?? '').toString().toLowerCase() != 'reports') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ادمین‌های فرعی اجازه تغییر آیدی و رمز عبور را ندارند.')));
      return;
    }
    final username = TextEditingController(text: (user['username'] ?? '').toString());
    final current = TextEditingController();
    final next = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('ویرایش اطلاعات حریم خصوصی'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: username, decoration: const InputDecoration(labelText: 'آیدی کاربری', prefixText: '@')),
        const SizedBox(height: 10), TextField(controller: current, obscureText: true, decoration: const InputDecoration(labelText: 'رمز عبور فعلی')),
        const SizedBox(height: 10), TextField(controller: next, obscureText: true, decoration: const InputDecoration(labelText: 'رمز عبور جدید (اختیاری)')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ذخیره'))],
    ));
    if (ok == true) {
      final changedUsername = username.text.trim() != (user['username'] ?? '').toString();
      if (current.text.isEmpty || (!changedUsername && next.text.isEmpty)) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('رمز فعلی و حداقل یک تغییر را وارد کن.'))); username.dispose(); current.dispose(); next.dispose(); return; }
      try {
        await Api.updateCredentials(username.text.trim(), current.text, next.text);
        final d = await Api.me();
        if (!mounted) return;
        setState(() => user = Map<String, dynamic>.from(d['user']));
        widget.onUserChanged(user);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اطلاعات حساب به‌روزرسانی شد.')));
      } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
    }
    username.dispose(); current.dispose(); next.dispose();
  }

  Future<void> _showAppUpdateDialog() async {
    await showDialog<void>(context: context, builder: (_) => const AppUpdateDialog());
  }

  Future<void> edit()async{final admin=user['role']=='admin';if(admin&&(user['username']??'').toString().toLowerCase()!='reports'){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ادمین‌های فرعی اجازه تغییر نام و توضیحات حساب را ندارند.')));return;}final n=TextEditingController(text:user['displayName']?.toString()??user['display_name']?.toString()??''),b=TextEditingController(text:user['bio']?.toString()??'');final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('ویرایش پروفایل'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:const InputDecoration(labelText:'نام نمایشی')),const SizedBox(height:10),TextField(controller:b,decoration:InputDecoration(labelText:'درباره من',helperText:admin?'بدون محدودیت برای حساب Reports':'حداکثر ۵۰ کاراکتر و ۵ خط'),maxLines:5,maxLength:admin?null:50,inputFormatters:[TextInputFormatter.withFunction((oldValue,newValue){final lines='${newValue.text}'.split('\n');if(lines.length>5)return oldValue;return newValue;})])])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('لغو')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ذخیره'))]));if(ok==true){try{await Api.updateProfile(n.text.trim(),b.text.trim(),(user['avatarUrl']??user['avatar_url']??'').toString());final d=await Api.me();setState(()=>user=Map<String,dynamic>.from(d['user']));widget.onUserChanged(user);await _loadOwnVideos();await _loadProfileStats();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}}}
}


class AppUpdateDialog extends StatefulWidget {
  const AppUpdateDialog({super.key});
  @override State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}
class _AppUpdateDialogState extends State<AppUpdateDialog> {
  bool loading=true; Map<String,dynamic>? announcement; String? error;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {try{final info=await PackageInfo.fromPlatform();final build=int.tryParse(info.buildNumber)??0;final d=await Api.latestAppUpdate(build:build);if(mounted)setState(()=>announcement=d['announcement']==null?null:Map<String,dynamic>.from(d['announcement']));}catch(e){if(mounted)setState(()=>error=e.toString());}finally{if(mounted)setState(()=>loading=false);}}
  @override Widget build(BuildContext context)=>AlertDialog(title:const Row(children:[Icon(Icons.system_update_alt),SizedBox(width:10),Text('اطلاعیه و بروزرسانی')]),content:loading?const SizedBox(height:70,child:Center(child:CircularProgressIndicator())):error!=null?Text(error!):announcement==null?const Text('شما از آخرین نسخه استفاده می‌کنید.'):SizedBox(width:340,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[Text((announcement!['title']??'اطلاعیه').toString(),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17)),const SizedBox(height:8),Text((announcement!['body']??'').toString())])),actions:[FilledButton(onPressed:loading?null:()=>Navigator.pop(context),child:const Text('تأیید'))]);
}

class AppUpdateAdminSection extends StatefulWidget { const AppUpdateAdminSection({super.key}); @override State<AppUpdateAdminSection> createState()=>_AppUpdateAdminSectionState(); }
class _AppUpdateAdminSectionState extends State<AppUpdateAdminSection> {
  final title=TextEditingController(),description=TextEditingController(),buildNumber=TextEditingController();
  String kind='notice'; bool busy=false; String? error; List history=[];
  @override void initState(){super.initState();_load();}
  @override void dispose(){title.dispose();description.dispose();buildNumber.dispose();super.dispose();}
  Future<void> _load()async{try{final d=await Api.admin('announcements');if(mounted)setState(()=>history=List.from(d['announcements']??[]));}catch(_) {}}
  Future<void> _publish()async{if(title.text.trim().isEmpty||description.text.trim().isEmpty||(kind=='update'&&(int.tryParse(buildNumber.text.trim())??0)<=0)){setState(()=>error='عنوان و توضیحات را وارد کن؛ برای بروزرسانی شماره ساخت لازم است.');return;}setState(() { busy=true; error=null; });try{await Api.admin('announcements',method:'POST',body:{'title':title.text.trim(),'description':description.text.trim(),'kind':kind,'minBuild':kind=='update'?int.parse(buildNumber.text.trim()):0});title.clear();description.clear();buildNumber.clear();await _load();if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('اطلاعیه منتشر شد.')));}catch(e){if(mounted)setState(()=>error=e.toString());}finally{if(mounted)setState(()=>busy=false);}}
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('انتشار اطلاعیه یا بروزرسانی',style:TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:8),TextField(controller:title,maxLength:100,decoration:const InputDecoration(labelText:'عنوان')),const SizedBox(height:8),TextField(controller:description,maxLines:4,maxLength:2000,decoration:const InputDecoration(labelText:'توضیحات')),const SizedBox(height:8),DropdownButtonFormField<String>(value:kind,decoration:const InputDecoration(labelText:'نوع اطلاعیه'),items:const [DropdownMenuItem(value:'notice',child:Text('اطلاعیه')),DropdownMenuItem(value:'update',child:Text('بروزرسانی'))],onChanged:(v)=>setState(()=>kind=v??'notice')),if(kind=='update')Padding(padding:const EdgeInsets.only(top:8),child:TextField(controller:buildNumber,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'شماره ساخت نسخه جدید'))),if(error!=null)Padding(padding:const EdgeInsets.only(top:8),child:Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error))),const SizedBox(height:10),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:busy?null:_publish,icon:busy?const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.campaign_outlined),label:Text(busy?'در حال انتشار…':'انتشار'))),if(history.isNotEmpty)...[const Divider(height:24),const Text('اطلاعیه‌های اخیر'),...history.take(5).map((a)=>ListTile(dense:true,title:Text(a['title']??''),subtitle:Text(a['kind']=='update'?'بروزرسانی':'اطلاعیه')))] ])));
}

class AdminPage extends StatefulWidget{final bool isRoot;const AdminPage({super.key,this.isRoot=false});@override State<AdminPage> createState()=>_AdminPageState();}
class _AdminPageState extends State<AdminPage> {
  Map<String,dynamic>? stats; List reports=[],verified=[]; String? error; bool loading=true;
  @override void initState(){super.initState();load();}
  Future<void> load() async {
    if(mounted)setState(() { loading=true; error=null; });
    try {
      final a=await Api.admin('user-stats');
      final b=await Api.admin('reports');
      final c=widget.isRoot?await Api.admin('verified'):{'users':[]};
      if(mounted)setState(() { stats=a; reports=List.from(b['reports']??[]); verified=List.from(c['users']??[]); });
    } catch(e) { if(mounted)setState(()=>error=e.toString()); }
    finally { if(mounted)setState(()=>loading=false); }
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('پنل مدیریت'),actions:[IconButton(onPressed:load,icon:const Icon(Icons.refresh))]),
    body:loading?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Padding(padding:const EdgeInsets.all(20),child:Text('خطا: $error'))):RefreshIndicator(
      onRefresh:load,
      child:ListView(padding:const EdgeInsets.all(16),children:[
        const Text('آمار سامانه',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        Wrap(spacing:8,runSpacing:8,children:(stats!['totals'] as Map).entries.map((e)=>Chip(label:Text('${e.key}: ${e.value??0}'))).toList()),
        const SizedBox(height:18),
        if(widget.isRoot)...[
          const Text('مدیریت اطلاعیه‌ها',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
          const AppUpdateAdminSection(),
          const SizedBox(height:16),
          const Text('مدیریت ادمین‌ها',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
          const AdminAccountsSection(),
        ],
        const SizedBox(height:18),
        const Text('گزارش‌های حساب',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        const AccountReportsSection(),
        const SizedBox(height:18),
        const Text('گزارش‌های ویدیو',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        ...reports.map((r)=>Card(child:ListTile(
          title:Text('${r['target_type']} • ${r['reason']}'),
          subtitle:Text('گزارش‌دهنده: @${r['reporter_username']??r['reporter_id']??'-'}\nگزارش‌شده: @${r['target_username']??r['reported_id']??'-'}'),
          trailing:PopupMenuButton<String>(
            onSelected:(status)async{try{await Api.admin('reports/${r['id']}/resolve',method:'POST',body:{'status':status});await load();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}},
            itemBuilder:(_)=>const [PopupMenuItem(value:'reviewed',child:Text('بررسی شد')),PopupMenuItem(value:'dismissed',child:Text('رد گزارش')),PopupMenuItem(value:'actioned',child:Text('اقدام شد'))],
          ),
        ))),
        const SizedBox(height:18),
        const Text('مدیریت کاربران',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        AdminUserSearch(onChanged:load,canManageVerified:widget.isRoot),
        const SizedBox(height:18),
        const Text('مسدودسازی و بازیابی حساب‌ها',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        AdminBanManagement(onChanged:load),
        if(widget.isRoot)...[
          const SizedBox(height:18),
          const Text('حساب‌های تأییدشده',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
          ...verified.map((u)=>ListTile(
            title:Text(u['display_name']??u['username']),subtitle:Text('@${u['username']}'),
            trailing:IconButton(icon:const Icon(Icons.verified_user,color:cyan),onPressed:()async{try{await Api.admin('verified/${u['id']}',method:'DELETE');await load();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}}),
          )),
          const SizedBox(height:10),
          const Text('برای اعطا یا لغو تیک آبی، کاربر را در بخش جست‌وجو پیدا کنید.'),
        ],
      ]),
    ),
  );
}

class AccountReportsSection extends StatefulWidget {
  const AccountReportsSection({super.key});
  @override State<AccountReportsSection> createState() => _AccountReportsSectionState();
}
class _AccountReportsSectionState extends State<AccountReportsSection> {
  List reports=[]; bool loading=true; String? error;
  @override void initState(){super.initState();load();}
  Future<void> load() async {
    try { final d=await Api.admin('account-reports',query:{'status':'open'}); if(mounted)setState(()=>reports=List.from(d['reports']??[])); }
    catch(e){if(mounted)setState(()=>error=e.toString());}
    finally{if(mounted)setState(()=>loading=false);}
  }
  Future<void> resolve(dynamic id,String status) async {
    try { await Api.admin('account-reports/$id/resolve',method:'POST',body:{'status':status}); await load(); }
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  }
  @override Widget build(BuildContext context) => Card(
    child: Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      if(loading) const LinearProgressIndicator(),
      if(error!=null) Text(error!),
      if(!loading&&reports.isEmpty&&error==null) const Text('گزارش حساب بازی وجود ندارد.'),
      ...reports.map((r)=>ListTile(
        contentPadding:EdgeInsets.zero,
        title:Text('${r['reason']}'),
        subtitle:Text('گزارش‌دهنده: @${r['reporter_username']??r['reporter_id']??'-'}\nگزارش‌شده: @${r['target_username']??r['reported_id']??'-'}'),
        trailing:PopupMenuButton<String>(onSelected:(v)=>resolve(r['id'],v),itemBuilder:(_)=>const [
          PopupMenuItem(value:'reviewed',child:Text('بررسی شد')),
          PopupMenuItem(value:'dismissed',child:Text('رد گزارش')),
          PopupMenuItem(value:'actioned',child:Text('اقدام شد')),
        ]),
      )),
    ])),
  );
}
class AdminAccountsSection extends StatefulWidget {
  const AdminAccountsSection({super.key});
  @override State<AdminAccountsSection> createState()=>_AdminAccountsSectionState();
}
class _AdminAccountsSectionState extends State<AdminAccountsSection> {
  final username=TextEditingController(),display=TextEditingController(),password=TextEditingController();
  List admins=[]; bool busy=false; String? error;
  @override void initState(){super.initState();load();}
  @override void dispose(){username.dispose();display.dispose();password.dispose();super.dispose();}
  Future<void> load() async {
    try { final d=await Api.admin('admins'); if(mounted)setState(()=>admins=List.from(d['admins']??[])); }
    catch(e){if(mounted)setState(()=>error=e.toString());}
  }
  Future<void> create() async {
    if(username.text.trim().isEmpty||display.text.trim().isEmpty||password.text.length<10){setState(()=>error='آیدی، نام نمایشی و رمز حداقل ۱۰ نویسه‌ای را وارد کن.');return;}
    setState((){busy=true;error=null;});
    try { await Api.admin('admins',method:'POST',body:{'username':username.text.trim(),'displayName':display.text.trim(),'password':password.text}); username.clear();display.clear();password.clear();await load(); }
    catch(e){if(mounted)setState(()=>error=e.toString());}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> remove(dynamic id) async {
    try { await Api.admin('admins/$id',method:'DELETE'); await load(); }
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  }
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(children:[
    TextField(controller:username,decoration:const InputDecoration(labelText:'آیدی ادمین جدید')),
    TextField(controller:display,decoration:const InputDecoration(labelText:'نام نمایشی')),
    TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'رمز عبور (حداقل ۱۰ نویسه)')),
    const SizedBox(height:8),SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:create,child:Text(busy?'در حال ثبت…':'افزودن ادمین'))),
    if(error!=null)Text(error!),const Divider(),
    ...admins.map((a)=>ListTile(title:Text(a['display_name']??a['username']),subtitle:Text('@${a['username']} • ${a['id']}'),trailing:(a['username']??'').toString().toLowerCase()=='reports'?const Icon(Icons.lock):IconButton(icon:const Icon(Icons.delete_outline,color:Colors.red),onPressed:()=>remove(a['id'])))),
  ])));
}

class AdminBanManagement extends StatefulWidget {
  final VoidCallback onChanged;
  const AdminBanManagement({super.key, required this.onChanged});
  @override
  State<AdminBanManagement> createState() => _AdminBanManagementState();
}

class _AdminBanManagementState extends State<AdminBanManagement> {
  final search = TextEditingController();
  final bannedSearch = TextEditingController();
  List<Map<String, dynamic>> matches = [];
  List<Map<String, dynamic>> banned = [];
  bool searching = false, loadingBanned = false, busy = false;
  String? searchError, bannedError;

  @override
  void initState() { super.initState(); loadBanned(); }
  @override
  void dispose() { search.dispose(); bannedSearch.dispose(); super.dispose(); }

  Future<void> findAccount() async {
    final q = search.text.trim();
    if (q.length < 2) { setState(() { searchError = 'حداقل دو نویسه وارد کنید.'; matches = []; }); return; }
    setState(() { searching = true; searchError = null; });
    try {
      final d = await Api.admin('users', query: {'q': q});
      final list = List<Map<String, dynamic>>.from((d['users'] ?? []).map((x) => Map<String, dynamic>.from(x)));
      if (!mounted) return;
      setState(() { matches = list; if (list.isEmpty) searchError = 'حسابی پیدا نشد.'; });
    } catch (e) { if (mounted) setState(() => searchError = e.toString()); }
    finally { if (mounted) setState(() => searching = false); }
  }

  Future<void> loadBanned() async {
    setState(() { loadingBanned = true; bannedError = null; });
    try {
      final q = bannedSearch.text.trim();
      final d = await Api.admin('banned-users', query: {if (q.isNotEmpty) 'q': q});
      final list = List<Map<String, dynamic>>.from((d['users'] ?? d['bannedUsers'] ?? []).map((x) => Map<String, dynamic>.from(x)));
      if (mounted) setState(() => banned = list);
    } catch (e) { if (mounted) setState(() => bannedError = e.toString()); }
    finally { if (mounted) setState(() => loadingBanned = false); }
  }

  Future<void> setBan(Map<String, dynamic> user, bool ban) async {
    final id = (user['id'] ?? '').toString();
    if (id.isEmpty) return;
    setState(() => busy = true);
    try {
      await Api.admin('users/${Uri.encodeComponent(id)}/${ban ? 'ban' : 'unban'}', method: 'POST');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ban ? 'حساب مسدود شد.' : 'مسدودیت حساب برداشته شد.')));
      await findAccount();
      await loadBanned();
      widget.onChanged();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('عملیات ناموفق بود: $e')));
    } finally { if (mounted) setState(() => busy = false); }
  }

  bool isBanned(Map<String, dynamic> u) => (u['status'] ?? '').toString() == 'suspended' || u['is_banned'] == true || u['is_banned'] == 1;
  Widget accountTile(Map<String, dynamic> u, {required bool allowBan}) {
    final username = (u['username'] ?? 'بدون نام کاربری').toString();
    final display = (u['display_name'] ?? u['displayName'] ?? username).toString();
    return Card(child: ListTile(
      leading: CircleAvatar(child: Text(username.isEmpty ? '?' : username[0].toUpperCase())),
      title: Text(display), subtitle: Text('@$username  •  ${u['id'] ?? ''}', maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: FilledButton.tonal(onPressed: busy ? null : () => setBan(u, allowBan), child: Text(allowBan ? 'مسدود کردن' : 'رفع مسدودیت')),
    ));
  }

  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const Text('جست‌وجوی مستقل برای مسدودسازی', style: TextStyle(fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    Row(children: [Expanded(child: TextField(controller: search, textInputAction: TextInputAction.search, onSubmitted: (_) => findAccount(), decoration: const InputDecoration(labelText: 'نام کاربری یا شناسه کاربری'))), IconButton(onPressed: searching || busy ? null : findAccount, icon: const Icon(Icons.search))]),
    if (searching) const LinearProgressIndicator(),
    if (searchError != null) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(searchError!)),
    ...matches.map((u) => accountTile(u, allowBan: !isBanned(u))),
    const Divider(height: 28),
    const Text('حساب‌های مسدودشده', style: TextStyle(fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    Row(children: [Expanded(child: TextField(controller: bannedSearch, textInputAction: TextInputAction.search, onSubmitted: (_) => loadBanned(), decoration: const InputDecoration(labelText: 'جست‌وجو در حساب‌های مسدود'))), IconButton(onPressed: loadingBanned || busy ? null : loadBanned, icon: const Icon(Icons.search))]),
    if (loadingBanned) const LinearProgressIndicator(),
    if (bannedError != null) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(bannedError!)),
    if (!loadingBanned && banned.isEmpty && bannedError == null) const Padding(padding: EdgeInsets.all(8), child: Text('حساب مسدودشده‌ای پیدا نشد.')),
    ...banned.map((u) => accountTile(u, allowBan: false)),
  ])));
}

class AdminUserSearch extends StatefulWidget {
  final VoidCallback onChanged;
  final bool canManageVerified;
  const AdminUserSearch({super.key, required this.onChanged, this.canManageVerified=false});
  @override
  State<AdminUserSearch> createState() => _AdminUserSearchState();
}

class _AdminUserSearchState extends State<AdminUserSearch> {
  final q = TextEditingController();
  bool busy = false;
  String? error;
  List users = [];

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  Future<void> run() async {
    final query = q.text.trim();
    if (query.length < 2) {
      setState(() {
        error = 'حداقل دو حرف از نام کاربری، نام نمایشی یا شناسه را وارد کنید.';
        users = [];
      });
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final data = await Api.admin('users', query: {'q': query});
      if (!mounted) return;
      setState(() => users = List.from(data['users'] ?? []));
      if (users.isEmpty) {
        setState(() => error = 'کاربری با این مشخصات پیدا نشد.');
      }
    } catch (e) {
      if (mounted) setState(() => error = 'خطا در جست‌وجوی کاربران: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  bool isVerified(dynamic value) => value == true || value == 1 || value == '1';

  Future<void> toggleVerified(Map user) async {
    final id = (user['id'] ?? '').toString();
    final username = (user['username'] ?? '').toString();
    if (id.isEmpty && username.isEmpty) return;
    final verified = isVerified(user['is_verified'] ?? user['isVerified']);
    setState(() => busy = true);
    try {
      if (verified) {
        await Api.admin('verified/${Uri.encodeComponent(id)}', method: 'DELETE');
      } else {
        // The deployed Worker supports granting verification by username or userId.
        await Api.admin('verified', method: 'POST', body: {
          if (username.isNotEmpty) 'username': username else 'userId': id,
        });
      }
      await run();
      widget.onChanged();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(verified ? 'تیک آبی لغو شد.' : 'تیک آبی با موفقیت اعطا شد.'),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('عملیات تیک آبی ناموفق بود: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(children: [
        Expanded(child: TextField(
          controller: q,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => run(),
          decoration: const InputDecoration(
            labelText: 'جست‌وجو با نام کاربری، نام نمایشی یا شناسه',
          ),
        )),
        IconButton(onPressed: busy ? null : run, icon: const Icon(Icons.search)),
      ]),
      if (busy) const LinearProgressIndicator(),
      if (error != null) Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(error!, textAlign: TextAlign.center),
      ),
      ...users.map((raw) {
        final user = Map<String, dynamic>.from(raw as Map);
        final verified = isVerified(user['is_verified'] ?? user['isVerified']);
        final username = (user['username'] ?? '').toString();
        final name = (user['display_name'] ?? user['displayName'] ?? username).toString();
        return Card(child: ListTile(
          title: Row(children: [
            Flexible(child: Text(name, overflow: TextOverflow.ellipsis)),
            if (verified) ...[
              const SizedBox(width: 5),
              Image.asset('assets/icons/verified_badge.png', width: 18, height: 18),
            ],
          ]),
          subtitle: Text('@$username\n${user['id'] ?? ''}', maxLines: 2),
          isThreeLine: true,
          trailing: widget.canManageVerified ? TextButton(
            onPressed: busy ? null : () => toggleVerified(user),
            child: Text(verified ? 'لغو تیک' : 'اعطای تیک'),
          ) : null,
        ));
      }),
    ],
  );
}

