package eu.kanade.tachiyomi.animeextension.pt.tomatobr;
import java.io.*;
import java.nio.file.*;
import java.util.*;
public final class TitleTest {
 static int count;
 static void check(String actual,String result){
  if(!actual.equals(result))throw new AssertionError(actual+" expected "+result);
  count++;
 }
 static void expect(String s,String r){check(Titles.query(s,""),r);}
 public static void main(String[] args)throws Exception{
  Map<String,String> db=new HashMap<>();
  for(String line:Files.readAllLines(Paths.get("titles.tsv"))){String[] fields=line.split("\t");db.put(fields[0],fields[1]);}
  Titles.catalog=db;
  expect("進撃の巨人 第２期","Shingeki no Kyojin Season 2");
  expect("Attack on Titan 2nd Season","Shingeki no Kyojin Season 2");
  expect("Attack on Titan S02","Shingeki no Kyojin Season 2");
  expect("Attack on Titan 2ª Temporada","Shingeki no Kyojin Season 2");
  expect("My Hero Academia Season 3","Boku no Hero Season 3");
  expect("僕のヒーローアカデミア 第三期","Boku no Hero Season 3");
  expect("Boku no Hero Academia 3rd Season","Boku no Hero Season 3");
  expect("Demon Slayer","Kimetsu no Yaiba");
  expect("鬼滅の刃","Kimetsu no Yaiba");
  expect("Food Wars!","Food Wars! Shokugeki no Soma");
  expect("食戟のソーマ","Food Wars! Shokugeki no Soma");
  expect("呪術廻戦 第2期","Jujutsu Kaisen Season 2");
  expect("ハイキュー!! 第3期","Haikyuu!! Season 3");
  expect("Overlord","Overlord");
  expect("オーバーロード","Overlord");
  expect("ソードアート・オンライン","Sword Art Online");
  expect("七つの大罪","Nanatsu no Taizai");
  expect("転生したらスライムだった件","Tensei shitara Slime Datta Ken");
  expect("探偵はもう、死んでいる。 第2期","Tantei wa Mou, Shindeiru. Season 2");
  expect("Boku no Hero Academia 3","Boku no Hero Season 3");
  expect("My Hero Academia 3","Boku no Hero Season 3");
  expect("PSYREN [Dub]","PSYREN");
  expect("One Piece","One Piece");
  expect("86","86");
  expect("Mob Psycho 100","Mob Psycho 100");
  expect("id:452","id:452");
  expect("https://tomatoanimes.com/watch?id=5","https://tomatoanimes.com/watch?id=5");
  check(Titles.query("進撃の巨人 第２期","進撃の巨人=Exemplo"),"Exemplo Season 2");
  check(Titles.episode("[Legendado] Episódio 8.0","Legendado • T2",8),"LEG • Ep. 8");
  check(Titles.episode("Retorno","Dublado",4.5f),"DUB • Retorno");
  check(Titles.episode("[Dublado] T2 • Início de Jogo","Dublado • Temporada 2",39),"DUB • Início de Jogo");
  check(Titles.episode("[Dublado] Overlord IV • Um título","Dublado • Overlord IV",2),"DUB • Um título");
  check(Titles.episode("null","Legendado",1),"LEG • Ep. 1");
  check(Titles.episode(null,"Legendado",2),"LEG • Ep. 2");
  System.out.println(count+" checks passed, "+db.size()+" aliases");
 }
}
