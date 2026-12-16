package eu.kanade.tachiyomi.animeextension.pt.tomatobr;
import java.util.*;
import java.util.regex.*;
import java.io.*;

final class Edition {
 static final Map<String,Edition> index=new HashMap<>();
 static final String SEP="#edition=";
 static final Pattern SPECIAL=Pattern.compile("(?iu)^(.*?)[ :–-]+(?:the )?(ova|oad|movie|filme|special|especial|ovas|oads|movies|filmes)(?:\\s*(\\d+))?$");
 static final Pattern PART=Pattern.compile("(?iu)^(.*?)[ :–-]+(?:part|parte|cour)\\s*(\\d{1,2})$");
 static final Pattern ROMAN=Pattern.compile("(?iu)^(.*) (II|III|IV|V|VI|VII|VIII|IX|X)$");
 static final Pattern SUBTITLE=Pattern.compile("^(.{3,}?)\\s*[:：]\\s*(.{3,})$");
 final String base,code,group;
 Live live;
 final int low,high;
 Edition(String name,String code){
  this.base=name;this.code=code;
  int i=code.indexOf('~');group=i<0?code:code.substring(0,i);
  if(i<0){low=0;high=0;}
  else{String[] range=code.substring(i+1).split("-");low=Integer.parseInt(range[0]);high=Integer.parseInt(range[1]);}
 }
 static void load(InputStream in)throws IOException{
  try(BufferedReader r=new BufferedReader(new InputStreamReader(in,"UTF-8"))){
   String line;while((line=r.readLine())!=null){
    String[] a=line.split("\t");if(a.length==3)index.put(a[0],new Edition(a[1],a[2]));
   }
  }
 }
 static String key(String s){return Titles.key(s);}
 static Edition resolve(String original,String aliases){
  String text=original.trim().replaceFirst("(?iu)\\s*[\\[(](dub|sub|dubbed|dublado|legendado)[\\])]$","").trim();
  if(text.isEmpty()||text.startsWith("id:")||text.startsWith("http"))return new Edition(text,"all");
  if(text.startsWith("all:"))return new Edition(Titles.query(text.substring(4),aliases),"all");
  String mapped=Titles.query(text,aliases);
  boolean manual=!aliases.isEmpty()&&!mapped.equals(Titles.query(text,""));
  String normalized=(manual?mapped:text).replaceFirst("(?iu)\\s+(?:parte|cour|pt\\.?)\\s*0?(\\d+)$"," Part $1");
  Edition hit=index.get(key(normalized));
  if(hit!=null)return hit;
  hit=index.get(key(mapped));if(hit!=null)return hit;
  Matcher season=Titles.SEASON.matcher(mapped);
  if(season.matches()){
   int n=1;
   for(int i=2;i<=season.groupCount();i++)if(season.group(i)!=null)n=Integer.parseInt(season.group(i));
   String base=season.group(1).trim();
   return numbered(base,n);
  }
  Matcher roman=ROMAN.matcher(mapped);
  if(roman.matches())return numbered(roman.group(1),Arrays.asList("","I","II","III","IV","V","VI","VII","VIII","IX","X").indexOf(roman.group(2).toUpperCase(Locale.ROOT)));
  Matcher extra=SPECIAL.matcher(text);
  if(extra.matches()){
   String t=extra.group(2).toLowerCase(Locale.ROOT);
   String kind=t.startsWith("o")?"ova":t.startsWith("m")||t.startsWith("f")?"movie":"special";
   return new Edition(Titles.query(extra.group(1),aliases),kind+(extra.group(3)==null?"":extra.group(3)));
  }
  Matcher part=PART.matcher(text);
  if(part.matches()){
   Edition parent=resolve(part.group(1),aliases);
   return new Edition(parent.base,"part"+part.group(2));
  }
  Matcher sub=SUBTITLE.matcher(text);
  if(sub.matches()&&key(sub.group(2)).length()>2&&sub.group(2).matches("(?iu).*(arc|movie|ova|special|filme|編)$"))
    return new Edition(Titles.query(sub.group(1),aliases),key(sub.group(2)));
  return new Edition(mapped,"s1");
 }
 static Edition numbered(String base,int n){
  String k=key(base);
  if(k.equals("overlord")&&n>=1&&n<=4)return new Edition(base,"overlord"+new String[]{"","","ii","iii","iv"}[n]);
  if(k.equals("kimetsunoyaiba")&&n>=1&&n<=4)return new Edition(base,new String[]{"","kimetsunoyaiba","mugentrainarc+entertainmentdistrictarc","swordsmithvillagearc","hashiratrainingarc"}[n]);
  if(k.equals("shingekinokyojin")&&n==4)return new Edition(base,"finalseason");
  if(k.equals("swordartonline")&&n==3)return new Edition(base,"alicization");
  if(k.equals("nanatsunotaizai")&&n>=1&&n<=4)return new Edition(base,new String[]{"","thesevendeadlysins","ressureicaodosdezmandamentos","iraimperialdosdeuses","ojulgamentododragao"}[n]);
  return new Edition(base,"s"+n);
 }
 boolean accepts(float n){return high==0||n>=low&&n<=high;}
 static String cleanGroup(String value){return key(value.replaceFirst("(?iu)^\\s*\\(?(?:legendado|dublado|dubbed|subbed)\\)?\\s*",""));}
 int score(String label,String series,int number,int parsed){
  String k=cleanGroup(label);
  if(group.equals("all"))return 1;
  if(group.matches("s[0-9]+")&&k.matches(".*(?:oads?|ovas?|filmes?|movies?|specials?|extras?)\\d*$"))return 0;
  if(group.matches("s[0-9]+")){
   int want=Integer.parseInt(group.substring(1));
   if(parsed>0)return parsed==want?5:0;
   if(want==1&&k.equals(series))return 5;
   if(k.equals(series+want)||k.equals("season"+want)||k.equals("temporada"+want))return 5;
   if(k.matches(".*(movie|filme|ova[0-9]*$|oads?$|especial|special|recap|trailer|extras|preview).*"))return 0;
   if(want==1&&number==1)return 2;
   return 0;
  }
  if(Arrays.asList(group.split("[+]")).contains(k))return 5;
  if(group.equals("ova")&&k.matches(".*(ova|oad)s?([0-9]+)?$"))return 3;
  if(group.matches("ova[0-9]+")&&k.matches(".*(ova|oad)"+group.substring(3)+"$"))return 4;
  if(group.matches("movie[0-9]+")&&k.matches(".*(movie|filme)"+group.substring(5)+"$"))return 4;
  if(group.equals("movie")&&k.matches(".*(movie|filme).*"))return 3;
  if(group.equals("special")&&k.matches(".*(special|especial|extraedition).*"))return 3;
  if(group.length()>3&&k.equals(series+group))return 4;
  if(group.startsWith("part")&&k.matches(".*(parte?|cour)"+group.substring(4)+"$"))return 3;
  return 0;
 }
}
