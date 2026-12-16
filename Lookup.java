package eu.kanade.tachiyomi.animeextension.pt.tomatobr;
import android.content.SharedPreferences;
import java.io.*;
import java.net.URL;
import java.util.*;
import javax.net.ssl.HttpsURLConnection;
import org.json.*;

final class Lookup {
 private static long waitUntil;
 private static final String FIELDS="id format episodes title{romaji english native} synonyms startDate{year month day} relations{edges{relationType node{id type format episodes title{romaji english native}}}}";
 static synchronized Live find(SharedPreferences prefs,String title,int id,boolean enabled){
  return resolve(prefs,title,id,enabled,0);
 }
 private static Live resolve(SharedPreferences prefs,String title,int id,boolean enabled,int depth){
  if(depth>3)return null;
  String key=Live.norm(title);
  if(id==0&&(key.length()<2||title.length()>220||title.contains("://")||title.contains("@")||title.startsWith("id:")||title.startsWith("all:")))return null;
  long now=System.currentTimeMillis();
  int known=id>0?id:prefs.getInt("plus18_q_"+key,0);
  Live old=null;
  try{
   if(known>0){
    old=new Live(new JSONObject(prefs.getString("plus18_m_"+known,"")));
    if(prefs.getLong("plus18_t_"+known,0)>now-86400000L)return old;
   }
  }catch(Exception ignored){}
  if(!enabled||now<waitUntil||android.os.Looper.myLooper()==android.os.Looper.getMainLooper()||id==0&&prefs.getLong("plus18_miss_"+key,0)>now-900000)return old;
  HttpsURLConnection h=null;
  try{
   String query=id>0?"query($id:Int!){Media(id:$id,type:ANIME){"+FIELDS+"}}":"query($q:String!){Page(perPage:5){media(search:$q,type:ANIME){"+FIELDS+"}}}";
   JSONObject vars=new JSONObject();if(id>0)vars.put("id",id);else vars.put("q",title);
   h=(HttpsURLConnection)new URL("https://graphql.anilist.co").openConnection();
   h.setInstanceFollowRedirects(false);h.setConnectTimeout(2400);h.setReadTimeout(3200);
   h.setRequestMethod("POST");h.setDoOutput(true);h.setRequestProperty("Content-Type","application/json");
   h.setRequestProperty("User-Agent","TomatoPlus/14.2020");h.setRequestProperty("Accept","application/json");
   try(OutputStream out=h.getOutputStream()){out.write(new JSONObject().put("query",query).put("variables",vars).toString().getBytes("UTF-8"));}
   int status=h.getResponseCode();
   if(status!=200){waitUntil=now+(status==429?90000:15000);return old;}
   ByteArrayOutputStream b=new ByteArrayOutputStream();
   try(InputStream in=h.getInputStream()){
    byte[] buf=new byte[4096];int n;
    while((n=in.read(buf))!=-1){if(b.size()+n>262144)return old;b.write(buf,0,n);}
   }
   JSONObject data=new JSONObject(b.toString("UTF-8")).getJSONObject("data");
   JSONArray items=id>0?new JSONArray().put(data.getJSONObject("Media")):data.getJSONObject("Page").getJSONArray("media");
   Live best=null;int top=0;
   for(int i=0;i<items.length();i++){
    Live l=new Live(items.getJSONObject(i));
    int score=id>0?(l.id==id?5:0):l.confidence(key);
    if(score>top){top=score;best=l;}else if(score==top)best=null;
   }
   if(best==null){if(id==0)prefs.edit().putLong("plus18_miss_"+key,now).apply();return old;}
   if(best.part>2&&best.part<=5&&best.previous>0&&best.previous!=best.id){
    Live earlier=resolve(prefs,"",best.previous,true,depth+1);
    if(earlier!=null&&earlier.part==best.part-1&&earlier.count>0&&earlier.offset>0){
     best.offset=earlier.offset+earlier.count;
     best.media.put("priorEpisodes",best.offset);
    }
   }
   SharedPreferences.Editor edit=prefs.edit().putString("plus18_m_"+best.id,best.media.toString()).putLong("plus18_t_"+best.id,now);
   if(id==0)edit.putInt("plus18_q_"+key,best.id);
   edit.apply();return best;
  }catch(Exception ignored){waitUntil=now+10000;return old;}
  finally{if(h!=null)h.disconnect();}
 }
}
