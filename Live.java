package eu.kanade.tachiyomi.animeextension.pt.tomatobr;
import java.util.*;
import java.util.regex.*;
import org.json.*;
final class Live {
 final JSONObject media;
 final int id,count;
 final boolean movie,extra;
 final LinkedHashSet<String> names=new LinkedHashSet<>(),roots=new LinkedHashSet<>(),searches=new LinkedHashSet<>();
 int season,part,offset,previous;
 boolean sequel,split,explicitPart;
 static String norm(String s){return Titles.key(s).replaceAll("([0-9]+)(st|nd|rd|th)season","season$1").replaceAll("(temporada)([0-9]+)","season$2").replaceAll("(parte|cour)([0-9]+)","part$2");}
 static int digit(String key,String prefix){
  Matcher m=Pattern.compile(prefix+"([1-9][0-9]?)(?![0-9])").matcher(key);
  return m.find()?Integer.parseInt(m.group(1)):0;
 }
 static String strip(String n){
  return n.replaceFirst("(?iu)[ :–-]+(?:part|parte|cour) *[0-9]+$","").replaceFirst("(?iu)(?:[ :–-]+(?:season *[0-9]+|[0-9]+(?:st|nd|rd|th) season|II|III|IV|V|VI)|第[0-9]+期)$","").trim();
 }
 static void titles(JSONObject node,Collection<String> out){
  JSONObject t=node.optJSONObject("title");if(t==null)return;
  for(String lang:new String[]{"romaji","english","native"})if(!t.isNull(lang)&&!t.optString(lang).trim().isEmpty())out.add(t.optString(lang).trim());
 }
 int confidence(String key){
  LinkedHashSet<String> main=new LinkedHashSet<>();titles(media,main);
  for(String n:main)if(norm(n).equals(key))return 4;
  for(String n:names)if(norm(n).equals(key))return 2;
  return 0;
 }
 void add(String title){
  if(title.length()<2||title.length()>220||title.contains("://")||title.startsWith("id:"))return;
  searches.add(title);
 }
 Live(JSONObject m)throws JSONException{
  media=m;id=m.getInt("id");count=m.optInt("episodes");
  String format=m.optString("format");movie=format.equals("MOVIE");extra=format.contains("SPECIAL")||format.equals("OVA");
  titles(m,names);
  JSONArray syn=m.optJSONArray("synonyms");
  if(syn!=null)for(int i=0;i<syn.length();i++)if(!syn.isNull(i))names.add(syn.optString(i));
  for(String name:names){
   String key=norm(name);
   if(season==0)season=digit(key,"season");
   if(part==0)part=digit(key,"part");
  }
  LinkedHashSet<String> parent=new LinkedHashSet<>();
  JSONArray edges=m.getJSONObject("relations").getJSONArray("edges");
  for(int i=0;i<edges.length();i++){
   JSONObject edge=edges.getJSONObject(i),node=edge.getJSONObject("node");
   String rel=edge.optString("relationType");
   if(rel.equals("ADAPTATION")||rel.equals("PARENT"))titles(node,roots);
   if(!node.optString("type").equals("ANIME"))continue;
   if(rel.equals("SEQUEL")||rel.equals("PREQUEL")){
    LinkedHashSet<String> attached=new LinkedHashSet<>();titles(node,attached);
    if(rel.equals("PREQUEL")){
     sequel=true;
     for(String a:attached)parent.add(strip(a));
    }
    for(String a:attached)for(String n:names){
     String prev=norm(strip(a)),cur=norm(strip(n));
     if(prev.length()<3||!prev.equals(cur))continue;
     int p=digit(norm(a),"part");
     if(rel.equals("SEQUEL")&&p==2&&part==0){split=true;part=1;}
     if(rel.equals("PREQUEL")&&part>2&&p==part-1)previous=node.optInt("id");
     if(rel.equals("PREQUEL")&&part==2&&p<=1)offset=node.optInt("episodes");
     if(rel.equals("PREQUEL")&&season==0&&part==0&&norm(n).equals(prev+"2"))season=2;
    }
   }
  }
  LinkedHashSet<String> main=new LinkedHashSet<>();titles(m,main);
  for(String n:main){
   String s=strip(n);
   if(!s.equals(n))roots.add(s);
   if(s.contains(":")&&(movie||extra||sequel||part>0))roots.add(s.substring(0,s.indexOf(':')).trim());
  }
  if(sequel||movie||extra||part>0||season>1){
   for(String s:roots){
    boolean related=false;
    for(String n:names)if(norm(n).startsWith(norm(s))){related=true;break;}
    if(related){add(Titles.query(s,""));add(s);}
   }
  }
  for(String s:main){add(strip(s));add(s);}
  for(String s:parent)if(!s.isEmpty()&&norm(main.iterator().next()).startsWith(norm(s)))add(s);
  for(String s:roots)add(s);
  if(season==0&&!movie&&!extra){
   for(String n:main){
    Matcher roman=Edition.ROMAN.matcher(n);
    if(roman.matches()){season=Arrays.asList("","I","II","III","IV","V","VI","VII","VIII","IX","X").indexOf(roman.group(2).toUpperCase(Locale.ROOT));break;}
   }
   if(season==0&&!sequel)season=1;
  }
  offset=m.optInt("priorEpisodes",offset);
 }
 static String core(String key){
  return key.replaceFirst("^(?:season(?:viii|vii|iii|iv|vi|ii|ix|v|i|x|[0-9]+)|o?filme|themovie|movie|episodioespecial|arco(?:do|da|de)?)","")
   .replaceFirst("(?:arc|hen|編|movie|filme)$","");
 }
 int score(String label,int parsed,int ordinal){
  String k=norm(Edition.cleanGroup(label)),c=core(k);
  int lp=digit(k,"part");
  if(lp>0&&lp!=part)return 0;
  boolean film=k.matches(".*(?:movie|filme).*");
  if(movie&&k.matches(".*(?:arc|hen|編)$"))return 0;
  if(!movie&&film||!extra&&k.matches(".*(?:ova|oad|especial|special)s?[0-9]*$"))return 0;
  if(parsed>0&&season>0&&season!=parsed&&!movie&&!extra&&lp==0)return 0;
  int best=0;
  for(String n:names){
   String v=norm(n);
   if((movie||extra||sequel)&&roots.contains(n)&&k.equals(v)&&strip(n).equals(n))continue;
   if(k.equals(v))best=Math.max(best,100);
   if(v.length()<4)continue;
   String w=v.replaceFirst("part[0-9]+$","");
   if(c.length()>=4&&(core(w).endsWith(c)||core(v).endsWith(c)))best=Math.max(best,75+(lp>0?10:0));
   for(String root:roots){
    String r=norm(root);
    if(r.length()<2||!w.startsWith(r))continue;
    String suffix=core(w.substring(r.length()));
    if(suffix.length()>=3&&c.equals(suffix))best=Math.max(best,92);
   }
  }
  if(lp>0&&lp==part&&k.equals("part"+part))return 94;
  if(best>0)return best;
  if(movie||extra)return 0;
  if(parsed<=0&&season>0&&k.matches(".*(?:s|season|temporada)0?"+season+"$"))return 55;
  if(season>0&&parsed==season)return 60;
  if(season==1&&ordinal==1&&parsed<=0)return 30;
  return 0;
 }
}
