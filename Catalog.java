package eu.kanade.tachiyomi.animeextension.pt.tomatobr;
import java.io.*;
import java.util.*;
import java.util.zip.*;
final class Catalog {
 static synchronized void load(){
  if(!Titles.catalog.isEmpty())return;
  try{
   android.content.Context app=(android.content.Context)Class.forName("android.app.ActivityThread").getMethod("currentApplication").invoke(null);
   String path=app.getPackageManager().getApplicationInfo("eu.kanade.tachiyomi.animeextension.pt.tomato",0).sourceDir;
   try(ZipFile apk=new ZipFile(path);InputStream in=apk.getInputStream(apk.getEntry("assets/titles.tsv"))){Edition.load(apk.getInputStream(apk.getEntry("assets/editions.tsv")));loadStream(in);}
  }catch(Exception ex){android.util.Log.w("TomatoPlus","Índice indisponível");}
 }
 static void loadStream(InputStream in)throws IOException{
  Map<String,String> map=new HashMap<>(180000);
  try(BufferedReader r=new BufferedReader(new InputStreamReader(in,"UTF-8"))){
   String line;while((line=r.readLine())!=null){
    int i=line.indexOf('\t');if(i>0)map.put(line.substring(0,i),line.substring(i+1));
   }
  }
  Titles.catalog=map;
 }
}
