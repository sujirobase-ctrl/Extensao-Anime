package eu.kanade.tachiyomi.animeextension.pt.tomatobr;
import java.io.*;
import java.util.*;
import java.net.URL;
import javax.net.ssl.HttpsURLConnection;
import org.json.*;

// Public airing dates only. The Tomato client, search text and login are never used here.
final class AirLookup {
 static long nextRequest;
 static final Map<Integer,Long> checked=new HashMap<>();
 static synchronized void fill(JSONObject schedule,Set<Integer> ids){
  long now=android.os.SystemClock.elapsedRealtime();
  if(now<nextRequest||ids.isEmpty())return;
  StringBuilder query=new StringBuilder("{");
  int count=0;
  for(int id:ids){
   if(id<=0||checked.getOrDefault(id,0L)>now||schedule.has(String.valueOf(id))&&!checked.containsKey(id))continue;
   query.append(" s").append(id).append(":Media(id:").append(id).append(",type:ANIME){id airingSchedule(page:1,perPage:50){nodes{episode airingAt}}}");
   if(++count>=3)break;
  }
  if(count==0)return;
  nextRequest=now+2500;
  HttpsURLConnection h=null;
  try{
   h=(HttpsURLConnection)new URL("https://graphql.anilist.co").openConnection();
   h.setInstanceFollowRedirects(false);h.setConnectTimeout(2000);h.setReadTimeout(2500);
   h.setRequestProperty("User-Agent","TomatoPlus/14.2020");h.setRequestMethod("POST");h.setDoOutput(true);h.setRequestProperty("Content-Type","application/json");
   try(OutputStream out=h.getOutputStream()){out.write(new JSONObject().put("query",query.append("}").toString()).toString().getBytes("UTF-8"));}
   if(h.getResponseCode()!=200){nextRequest=now+300000;return;}
   ByteArrayOutputStream b=new ByteArrayOutputStream();
   try(InputStream in=h.getInputStream()){
    byte[] buf=new byte[4096];int n;
    while((n=in.read(buf))!=-1){if(b.size()+n>131072)return;b.write(buf,0,n);}
   }
   JSONObject data=new JSONObject(b.toString("UTF-8")).getJSONObject("data");
   for(int id:ids){
    JSONObject media=data.optJSONObject("s"+id);
    if(media==null||media.optInt("id")!=id)continue;
    JSONArray entries=media.getJSONObject("airingSchedule").getJSONArray("nodes");
    JSONObject values=new JSONObject();
    for(int j=0;j<entries.length();j++){
     JSONObject entry=entries.getJSONObject(j);
     values.put(String.valueOf(entry.getInt("episode")),entry.getLong("airingAt"));
    }
    if(values.length()>0)schedule.put(String.valueOf(id),values);
    checked.put(id,now+21600000L);
   }
  }catch(Exception ignored){nextRequest=now+120000;}
  finally{if(h!=null)h.disconnect();}
 }
}
