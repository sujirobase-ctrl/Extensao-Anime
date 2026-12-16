package eu.kanade.tachiyomi.animeextension.pt.tomatobr;
import java.nio.file.*;
import java.util.*;
public class EditionTest {
 static int count;
 static void check(boolean ok,String what){if(!ok)throw new AssertionError(what);count++;}
 static void test(String title,String base,String code){
  Edition e=Edition.resolve(title,"");
  check(e.base.equals(base)&&e.code.equals(code),title+" -> "+e.base+" "+e.code+" expected "+base+" "+code);
 }
 public static void main(String[] args)throws Exception{
  Map<String,String> db=new HashMap<>();
  for(String line:Files.readAllLines(Paths.get("titles.tsv"))){String[] fields=line.split("\t");db.put(fields[0],fields[1]);}
  Titles.catalog=db;
  Edition.load(Files.newInputStream(Paths.get("editions.tsv")));
  String k="Kimetsu no Yaiba",a="Shingeki no Kyojin",h="Haikyuu!!",t="Tensei shitara Slime Datta Ken";
  test("Demon Slayer",k,"kimetsunoyaiba");
  test("鬼滅の刃",k,"kimetsunoyaiba");
  test("Jujutsu Kaisen","Jujutsu Kaisen","s1");
  test("Jujutsu Kaisen 0","Jujutsu Kaisen","jujutsukaisen0");
  test("劇場版 呪術廻戦 0","Jujutsu Kaisen","jujutsukaisen0");
  test("Jujutsu Kaisen 2nd Season","Jujutsu Kaisen","s2");
  test("Haikyuu!! Land vs Air",h,"haikyulandvsair");
  test("Haikyu!! The Dumpster Battle",h,"haikyufilmes~3-3");
  test("HAIKYU!! TO THE TOP Part 2",h,"s4~14-25");
  test("Haikyuu!! Riku vs. Kuu",h,"haikyulandvsair");
  test("Haikyuu!! OVA",h,"haikyuoads");
  test("Attack on Titan",a,"s1");
  test("Attack on Titan Season 3 Part 2",a,"s3~50-59");
  test("Attack on Titan Final Season Part 2",a,"finalseason~76-87");
  test("進撃の巨人 The Final Season Part 2",a,"finalseason~76-87");
  test("Attack on Titan The Last Attack",a,"thelastattack");
  test("Attack on Titan No Regrets",a,"attackontitanoads~4-5");
  test("Shingeki no Kyojin: Lost Girls",a,"attackontitanoads~6-8");
  test("Shingeki no Kyojin: Kuinaki Sentaku",a,"attackontitanoads~4-5");
  test("Demon Slayer Mugen Train Arc",k,"mugentrainarc");
  test("Demon Slayer Mugen Train Movie",k,"ofilmemugentrain");
  test("Demon Slayer: Kimetsu no Yaiba Entertainment District Arc",k,"entertainmentdistrictarc");
  test("鬼滅の刃 柱稽古編",k,"hashiratrainingarc");
  test("鬼滅の刃 刀鍛冶の里編",k,"swordsmithvillagearc");
  test("That Time I Got Reincarnated as a Slime OVA",t,"ova");
  test("転生したらスライムだった件 コリウスの夢",t,"ova2");
  test("That Time I Got Reincarnated as a Slime Season 2 Part 2",t,"s2~37-48");
  test("Overlord IV","Overlord","overlordiv");
  test("Overlord The Sacred Kingdom","Overlord","thesacredkingdom");
  test("My Hero Academia Season 3","Boku no Hero","s3");
  test("僕のヒーローアカデミア 第三期","Boku no Hero","s3");
  test("The Detective Is Already Dead Season 2","Tantei wa Mou, Shindeiru.","s2");
  test("86","86","s1");
  test("Monster","Monster","s1");
  test("all:Attack on Titan",a,"all");
  test("id:123","id:123","all");
  Edition e=Edition.resolve("Attack on Titan Final Season Part 2","");
  check(e.accepts(76)&&e.accepts(87)&&!e.accepts(75)&&!e.accepts(88),"part bounds");
  e=Edition.resolve("Jujutsu Kaisen","");
  check(e.score("(Dublado) Season I","jujutsukaisen",1,1)>0&&e.score("Season II","jujutsukaisen",2,2)==0,"season selection");
  check(e.score("OVA","jujutsukaisen",1,0)==0,"exclude OVA");
  test("Attack on Titan Season 3 Parte 2",a,"s3~50-59");
  test("Shingeki no Kyojin The Final Season Part 1",a,"finalseason~60-75");
  test("Attack on Titan The Final Chapters Special 2",a,"finalseason~89-89");
  test("Kimetsu no Yaiba Season 2",k,"mugentrainarc+entertainmentdistrictarc");
  test("Haikyuu!! S4 Part 2",h,"s4~14-25");
  test("Tensei shitara Slime Datta Ken 2nd Season Part 2",t,"s2~37-48");
  check(e.score("OVAs","jujutsukaisen",1,1)==0,"exclude extras marked season 1");
  for(Edition item:Edition.index.values()){
   if(!item.code.matches("[a-zA-Z0-9+]{1,90}(~[0-9]{1,5}-[0-9]{1,5})?")||item.high<item.low)throw new AssertionError(item.code);
  }
  System.out.println(count+" edition checks OK, "+Edition.index.size()+" aliases");
 }
}
