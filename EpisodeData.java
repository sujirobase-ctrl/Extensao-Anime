package eu.kanade.tachiyomi.animeextension.pt.tomatobr;
import org.json.*;
import eu.kanade.tachiyomi.animesource.model.SEpisode;
import java.util.*;
import java.util.zip.*;
import java.io.*;
final class EpisodeData {
 static final ThreadLocal<Edition> selected=new ThreadLocal<>();
 static final ThreadLocal<String> series=new ThreadLocal<>();
 private static JSONObject dates,seasons;
 public static void setSeries(JSONObject data){
  JSONObject meta=data.optJSONObject("anime_details");
  if(meta!=null)series.set(Titles.key(meta.optString("anime_name","")));
  Edition choice=selected.get();
  JSONArray groups=data.optJSONArray("anime_seasons");
  if(choice==null||choice.group.equals("all")||groups==null)return;
  int best=0;String winning="";boolean tie=false;JSONArray matches=new JSONArray();
  String name=series.get()==null?"":series.get();
  for(int i=0;i<groups.length();i++){
   JSONObject o=groups.optJSONObject(i);if(o==null)continue;
   String label=o.optString("season_name","");
   int score=choice.score(label,name,o.optInt("season_number"),TitleMatcher.seasonLabel(label));
   String group=Edition.cleanGroup(label);
   if(choice.live!=null){
    int parsed=TitleMatcher.seasonLabel(label);
    score=choice.live.score(label,parsed,o.optInt("season_number"));
    if(score>0&&score==best&&!group.equals(winning))tie=true;
   }
   if(score>best){best=score;matches=new JSONArray();winning=group;tie=false;}
   if(score>0&&score==best)matches.put(o);
  }
  if(choice.live!=null){
   if(tie)matches=new JSONArray();
   choice.live.explicitPart=Live.digit(Live.norm(winning),"part")>0;
   if(best==0&&groups.length()<=2){
    boolean exact=false,one=true;
    for(String t:choice.live.names)if(Titles.key(t).equals(name))exact=true;
    for(int i=0;i<groups.length();i++)if(groups.optJSONObject(i)==null||groups.optJSONObject(i).optInt("season_number")!=1)one=false;
    if(exact&&one)return;
   }
  }
  if(best==0&&choice.group.equals("s1")&&groups.length()==1)return;
  try{data.put("anime_seasons",matches);}catch(JSONException e){throw new IllegalStateException(e);}
 }
 static List<SEpisode> trim(List<SEpisode> eps,Live l){
  if(l.part==0||l.explicitPart||eps.isEmpty())return eps;
  TreeSet<Integer> numbers=new TreeSet<>();
  for(SEpisode e:eps)if(e.getEpisode_number()>0&&e.getEpisode_number()==(int)e.getEpisode_number())numbers.add((int)e.getEpisode_number());
  if(numbers.isEmpty())return eps;
  if(l.part>1&&l.offset==0)return Collections.emptyList();
  if(l.part==1&&l.count<=0)return eps;
  int low=numbers.first()+l.offset;
  List<SEpisode> out=new ArrayList<>();
  for(SEpisode e:eps)if(e.getEpisode_number()>=low&&(l.count<=0||e.getEpisode_number()<low+l.count))out.add(e);
  return out;
 }
 static synchronized JSONObject schedule()throws Exception{
  if(dates!=null)return dates;
  android.content.Context app=(android.content.Context)Class.forName("android.app.ActivityThread").getMethod("currentApplication").invoke(null);
  String path=app.getPackageManager().getApplicationInfo("eu.kanade.tachiyomi.animeextension.pt.tomato",0).sourceDir;
  try(ZipFile apk=new ZipFile(path);BufferedReader in=new BufferedReader(new InputStreamReader(apk.getInputStream(apk.getEntry("assets/air.json")),"UTF-8"))){dates=new JSONObject(in.readLine());
    try(BufferedReader ids=new BufferedReader(new InputStreamReader(apk.getInputStream(apk.getEntry("assets/seasons.json")),"UTF-8"))){seasons=new JSONObject(ids.readLine());}
    return dates;}
 }
 static int at(int n,int... ids){return n>0&&n<=ids.length?ids[n-1]:0;}
 static int id(String series,String g){
  int n=g.matches("temporada[0-9]+")?Integer.parseInt(g.substring(9)):0;
  switch(series){
   case "tanteiwamoushindeiru":return at(n,128712,152677);
   case "bokunohero":case "bokunoheroacademia":case "myheroacademia":return at(n,21459,21856,100166,104276,117193,139630,163139,182896);
   case "shingekinokyojin":return at(n,16498,20958,99147);
   case "haikyuu":case "haikyu":return at(n,20464,20992,21698,106625);
   case "jujutsukaisen":return at(n,113415,145064,172463);
   case "swordartonline":return at(n,11757,20594);
   case "tenseishitaraslimedattaken":return at(n,101280,108511,156822,182205);
   case "foodwarsshokugekinosoma":return at(Arrays.asList("","foodwarsthe3rdplate","foodwarsthe4thplate","foodwarsthefifthplate").indexOf(g),99255,109963,114043);
   case "overlord":return at(Arrays.asList("","overlord","overlordii","overlordiii","overlordiv").indexOf(g),20832,98437,101474,133844);
   case "kimetsunoyaiba":return at(Arrays.asList("","kimetsunoyaiba","mugentrainarc","entertainmentdistrictarc","swordsmithvillagearc","hashiratrainingarc").indexOf(g),101922,129874,142329,145139,166240);
   case "nanatsunotaizai":return at(Arrays.asList("","thesevendeadlysins","sinaisdaguerrasanta","ressureicaodosdezmandamentos","iraimperialdosdeuses","ojulgamentododragao").indexOf(g),20789,21385,99539,108928,116752);
   default:return seasons==null||n<1?0:seasons.optInt(series+"#"+n,0);
  }
 }
 static synchronized void enrich(List<SEpisode> eps,boolean online){
  String s=series.get();if(s==null)return;
  try{
   JSONObject air=schedule();
   Live current=selected.get()==null?null:selected.get().live;
   if(online&&current!=null)AirLookup.fill(air,Collections.singleton(current.id));
   if(online&&current==null){
    Set<Integer> ids=new LinkedHashSet<>();
    for(SEpisode e:eps){
     String group=e.getScanlator();
     if(group!=null)ids.add(id(s,Titles.key(group.substring(group.indexOf('•')+1))));
    }
    AirLookup.fill(air,ids);
   }
   Map<String,TreeSet<Integer>> numbers=new HashMap<>();
   for(SEpisode e:eps){
    int num=(int)e.getEpisode_number();
    if(num>0&&num==e.getEpisode_number())numbers.computeIfAbsent(e.getScanlator(),x->new TreeSet<>()).add(num);
   }
   for(SEpisode e:eps){
    String group=e.getScanlator();int num=(int)e.getEpisode_number();
    if(group==null||num<=0||num!=e.getEpisode_number()||e.getDate_upload()>0)continue;
    String g=Titles.key(group.substring(group.indexOf('•')+1));
    int id=id(s,g);
    if(s.equals("jujutsukaisen")&&g.equals("jujutsukaisen0"))id=131573;
    if(s.equals("kimetsunoyaiba")&&g.equals("ofilmemugentrain"))id=112151;
    if(s.equals("kimetsunoyaiba")&&g.equals("ofilmecasteloinfinitoi"))id=178788;
    if(s.equals("overlord")&&g.equals("thesacredkingdom"))id=133845;
    if(s.equals("swordartonline")&&g.equals("progressiveariaofastarlessnight"))id=124140;
    if(s.equals("swordartonline")&&g.equals("progressivescherzoofdeepnight"))id=140999;
    if(s.equals("tenseishitaraslimedattaken")&&g.equals("ova"))id=106509;
    if(s.equals("tenseishitaraslimedattaken")&&g.equals("ova2"))id=161802;
    if(s.equals("shingekinokyojin")&&g.equals("attackontitanoads")){
     if(num<=3)id=18397;else if(num<=5){id=20811;num-=3;}else{id=99634;num-=5;}
    }
    if(s.equals("shingekinokyojin")&&g.equals("finalseason")){
     if(num>=88){id=146984;num-=87;}else if(num>=76){id=131681;num-=75;}else{id=110277;num-=59;}
    }
    if(s.equals("haikyuu")&&g.equals("haikyufilmes")){id=at(num,98884,98885,153658);num=1;}
    if(s.equals("haikyuu")&&g.equals("haikyuoads")){id=at(num,20884,21348,107351);num=1;}
    if(s.equals("haikyuu")&&g.equals("haikyulandvsair"))id=111790;
    if(id==99147&&num>=38)num-=37;
    if(id==108511&&num>=24)num-=24;
    TreeSet<Integer> seq=numbers.get(group);
    JSONObject timetable=air.optJSONObject(String.valueOf(id));
    if(id!=99147&&id!=108511&&seq!=null&&seq.first()>1&&timetable!=null&&seq.size()==timetable.length()&&seq.last()-seq.first()+1==seq.size()&&timetable.has("1")&&timetable.has(String.valueOf(seq.size())))num-=seq.first()-1;
    if(id==99255&&num>12){id=100773;num-=12;}
    if(id==106625&&num>13){id=113538;num-=13;}
    if(id==99147&&num>12){id=104578;num-=12;}
    if(id==108511&&num>12){id=116742;num-=12;}
    if(current!=null){
     id=current.id;num=(int)e.getEpisode_number();
     if(seq!=null&&seq.first()>1&&seq.last()-seq.first()+1==seq.size()&&seq.size()==current.count)num-=seq.first()-1;
     JSONObject d=current.media.optJSONObject("startDate");
     if(num==1&&d!=null&&d.optInt("year")>1900&&d.optInt("month")>0&&d.optInt("day")>0){
      Calendar date=Calendar.getInstance(TimeZone.getTimeZone("UTC"));date.clear();date.set(d.optInt("year"),d.optInt("month")-1,d.optInt("day"),12,0);
      if(date.getTimeInMillis()<System.currentTimeMillis())e.setDate_upload(date.getTimeInMillis());
     }
    }
    JSONObject values=air.optJSONObject(String.valueOf(id));if(values==null)continue;
    long t=values.optLong(String.valueOf(num),0)*1000L;
    if(t>0&&t<System.currentTimeMillis())e.setDate_upload(t);
   }
  }catch(Exception ignored){}
 }
}
