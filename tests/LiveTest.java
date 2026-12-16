package eu.kanade.tachiyomi.animeextension.pt.tomatobr;
import org.json.*;
public class LiveTest {
 static int n;
 static void check(boolean ok){if(!ok)throw new AssertionError("test "+(n+1));n++;}
 static Live entry(String name,String en,String fmt,String other,String relation,int count){
  JSONObject obj=new JSONObject().put("id",1).put("format",fmt).put("episodes",12);
  obj.put("title",new JSONObject().put("romaji",name).put("english",en));
  JSONArray edges=new JSONArray();
  edges.put(new JSONObject().put("relationType","ADAPTATION").put("node",new JSONObject().put("type","MANGA").put("title",new JSONObject().put("romaji","Kumo").put("english","Cloud"))));
  if(other!=null)edges.put(new JSONObject().put("relationType",relation).put("node",new JSONObject().put("id",3).put("type","ANIME").put("episodes",count).put("title",new JSONObject().put("romaji",other))));
  obj.put("relations",new JSONObject().put("edges",edges));return new Live(obj);
 }
 public static void main(String[] args){
  check(Titles.catalog.isEmpty()&&Edition.index.isEmpty());
  Live a=entry("Kumo: Natsu-hen","Cloud: Summer Arc","TV","Kumo","PREQUEL",18);
  check(a.searches.iterator().next().equals("Kumo"));
  check(a.score("(Dublado) Summer Arc",0,6)>0);
  check(a.score("Winter Arc",0,5)==0);
  check(a.score("O Filme: Summer",0,2)==0);
  check(a.score("Season I",1,1)==0);
  check(a.confidence("cloudsummerarc")==4);
  check(a.confidence("cloud")==0);
  Live m=entry("Kumo: Natsu","Cloud: Summer","MOVIE","Kumo","PREQUEL",10);
  check(m.score("Summer Arc",0,1)==0);
  check(m.score("O Filme: Summer",0,2)>0);
  Live b=entry("Kumo: Natsu Part 2","Cloud: Summer Cour 2","TV","Kumo: Natsu","PREQUEL",9);
  check(b.offset==9&&b.part==2);
  check(b.score("Part 1",0,1)==0);
  check(b.score("Parte 2",0,2)>0);
  check(entry("Kumo: Natsu Part 3","Cloud Cour 3","TV","Kumo: Natsu Part 2","PREQUEL",9).previous==3);
  check(entry("Kumo: Natsu","Cloud","TV","Kumo: Natsu Part 2","SEQUEL",9).part==1);
  check(entry("Kumo","Cloud","TV",null,null,0).season==1);
  check(entry("Kumo IV","Cloud IV","TV","Kumo III","PREQUEL",10).season==4);
  check(entry("Kumo 2nd Season","Cloud Season 2","TV","Kumo","PREQUEL",11).score("Season II",2,4)>0);
  System.out.println(n+" checks without local indexes passed");
 }
}
