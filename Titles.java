package eu.kanade.tachiyomi.animeextension.pt.tomatobr;
import java.util.*;
import java.util.regex.*;
import java.text.Normalizer;

final class Titles {
 static final Pattern SEASON=Pattern.compile("(?iu)^(.*?)(?:[\\s:–-]*(?:第\\s*([0-9]{1,2})\\s*期|シーズン\\s*([0-9]{1,2}))|[\\s:–-]+(?:(?:season|temporada|s|t)\\s*([0-9]{1,2})|([0-9]{1,2})(?:st|nd|rd|th|a|ª)?\\s*(?:season|temporada)))$");
 static String key(String s){return Normalizer.normalize(s,Normalizer.Form.NFKD).toLowerCase(Locale.ROOT).replaceAll("[^\\p{L}\\p{N}]","");}
 static volatile Map<String,String> catalog=Collections.emptyMap();
 static String query(String original,String aliases){
  String q=original.trim();
  if(q.startsWith("id:")||q.startsWith("https://")||q.startsWith("http://"))return q;
  q=Normalizer.normalize(q,Normalizer.Form.NFKC).replaceAll("(?iu)\\s*[\\[(](?:dub|sub|dubbed|dublado|legendado)[\\])]$","").trim();
  Matcher japanese=Pattern.compile("^(.*)第([一二三四五六七八九十])期$").matcher(q);
  if(japanese.matches())q=japanese.group(1)+" Season "+("一二三四五六七八九十".indexOf(japanese.group(2))+1);
  Matcher m=SEASON.matcher(q);String season="";
  if(m.matches()&&!m.group(1).trim().isEmpty()){
   q=m.group(1).trim();
   for(int i=2;i<=m.groupCount();i++)if(m.group(i)!=null)season=" Season "+Integer.parseInt(m.group(i));
  }
  String k=key(q);
  for(String row:aliases.split("[;\\r\\n]")){
   String[] pair=row.split("=",2);
   if(pair.length==2&&!k.isEmpty()&&key(pair[0]).equals(k)&&!pair[1].trim().isEmpty()){
    return pair[1].trim()+season;
   }
  }
  String mapped=catalog.getOrDefault(k,q);
  if(key(mapped).equals("psyяen"))mapped="PSYREN";
  Matcher target=SEASON.matcher(mapped);
  if(season.isEmpty()&&target.matches()&&!target.group(1).trim().isEmpty()){
   mapped=target.group(1).trim();
   for(int i=2;i<=target.groupCount();i++)if(target.group(i)!=null)season=" Season "+Integer.parseInt(target.group(i));
  }
  if(key(mapped).equals("bokunoheroacademia"))mapped="Boku no Hero";
  if(key(mapped).equals("shokugekinosouma"))mapped="Food Wars! Shokugeki no Soma";
  return mapped+season;
 }
 static String episode(String name,String group,float number){
  String clean=name==null?"":name.trim().replaceFirst("^\\[[^\\]]*\\]\\s*","").replaceFirst("(?iu)^T\\d+\\s*[•:–-]\\s*","").trim();
  if(group!=null&&group.contains(" • ")){
   String prefix=group.substring(group.indexOf(" • ")+3).trim()+" • ";
   if(clean.startsWith(prefix))clean=clean.substring(prefix.length()).trim();
  }
  if(clean.equalsIgnoreCase("null"))clean="";
  String n=Float.isFinite(number)&&number>=0?(number==(int)number?String.valueOf((int)number):String.valueOf(number)):"";
  String title=clean.replaceFirst("(?iu)^(?:episódio|episode|ep\\.?)\\s*"+Pattern.quote(n)+"(?:\\.0)?(?:\\s*[-:–.]\\s*|$)","").trim();
  String audio=group==null?"":group.startsWith("Dublado")?"DUB":group.startsWith("Legendado")?"LEG":"";
  if(title.isEmpty())title="Ep. "+n;
  return (audio.isEmpty()?"":audio+" • ")+title;
 }
}
