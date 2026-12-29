package eu.kanade.tachiyomi.animeextension.pt.tomatobr;
import android.content.*;
import androidx.preference.*;
import eu.kanade.tachiyomi.animesource.model.*;
import okhttp3.*;
import java.util.*;
public final class TomatoPlus extends TomatoBR {
 private static final String ALIAS="plus_title_aliases", SHORT="plus_short_labels";
 private static final long ID=1536151880129782041L;
 public static void accepted(TomatoBR source,List<?> items){
  if(items==null||items.isEmpty())return;
  SharedPreferences prefs=source.getSourcePreferences();
  if(!prefs.getBoolean("tomato_session_needs_login",false))return;
  Context app=null;
  try{app=(Context)Class.forName("android.app.ActivityThread").getMethod("currentApplication").invoke(null);}catch(Exception ignored){}
  TomatoSession.renewed(app,prefs);
 }
 public String getName(){return "Tomato BR Plus";}
 public long getId(){return ID;}
 public SharedPreferences getSourcePreferences(){
  try{
   Context ctx=(Context)Class.forName("android.app.ActivityThread").getMethod("currentApplication").invoke(null);
   rememberContext(ctx);
   return ctx.getSharedPreferences("source_"+ID,Context.MODE_PRIVATE);
  }catch(Exception ex){throw new IllegalStateException("Não foi possível abrir as preferências",ex);}
 }
 public void setupPreferenceScreen(PreferenceScreen screen){
  super.setupPreferenceScreen(screen);
  SharedPreferences prefs=getSourcePreferences();
  EditTextPreference p=new EditTextPreference(screen.getContext());
  p.setKey(ALIAS);p.setTitle("Títulos alternativos");
  p.setSummary("A busca usa nomes em inglês e japonês. Para corrigir, use nome do catálogo = nome no Tomato. Separe pares por ponto e vírgula. Exemplo: 進撃の巨人 = Shingeki no Kyojin");
  p.setDefaultValue("");
  p.setOnPreferenceChangeListener((pref,value)->{
   String s=value.toString().trim();
   for(String row:s.split("[;\\r\\n]")){
    if(row.trim().isEmpty())continue;
    String[] pair=row.split("=",-1);
    if(pair.length!=2||pair[0].trim().isEmpty()||pair[1].trim().isEmpty()){
     android.widget.Toast.makeText(screen.getContext(),"Use nome = título no Tomato",0).show();return false;
    }
   }
   prefs.edit().putString(ALIAS,s).apply();return true;
  });
  screen.addPreference(p);
  SwitchPreferenceCompat compact=new SwitchPreferenceCompat(screen.getContext());
  compact.setKey(SHORT);compact.setTitle("Episódios compactos");compact.setDefaultValue(true);
  compact.setSummary("Mostra LEG ou DUB e título. Desative para incluir o número no texto. A temporada aparece no seletor.");
  compact.setOnPreferenceChangeListener((pref,value)->{prefs.edit().putBoolean(SHORT,(Boolean)value).apply();return true;});
  screen.addPreference(compact);
  SwitchPreferenceCompat dates=new SwitchPreferenceCompat(screen.getContext());
  dates.setKey("plus_air");dates.setTitle("Completar datas com AniList");dates.setDefaultValue(true);
  dates.setSummary("Busca o calendário de exibição pelo ID público da edição. Datas não publicadas ficam em branco.");
  dates.setOnPreferenceChangeListener((pref,value)->{prefs.edit().putBoolean("plus_air",(Boolean)value).apply();return true;});
  screen.addPreference(dates);
  SwitchPreferenceCompat auto=new SwitchPreferenceCompat(screen.getContext());
  auto.setKey("plus_editions");auto.setTitle("Seleção automática");auto.setDefaultValue(true);
  auto.setSummary("Separa temporada, arco, parte, especial, OVA e filme. Desative para ver todos os grupos e atualize os episódios.");
  auto.setOnPreferenceChangeListener((pref,value)->{prefs.edit().putBoolean("plus_editions",(Boolean)value).apply();return true;});
  screen.addPreference(auto);
  SwitchPreferenceCompat live=new SwitchPreferenceCompat(screen.getContext());
  live.setKey("plus_live");live.setTitle("Reconhecer novos títulos pelo AniList");live.setDefaultValue(true);
  live.setSummary("Consulta títulos e edições ausentes do índice. Envia o nome ou ID ao AniList e guarda o resultado neste dispositivo.");
  live.setOnPreferenceChangeListener((pref,value)->{prefs.edit().putBoolean("plus_live",(Boolean)value).apply();return true;});
  screen.addPreference(live);
 }

 private boolean auto(){return getSourcePreferences().getBoolean("plus_editions",true);}
 private static Request tagged(Request r,Edition e){return r.newBuilder().tag(Edition.class,e).build();}
 private static Edition selection(Response response){return (Edition)response.request().tag(Edition.class);}
 private static SAnime clean(SAnime a){
  String url=a.getUrl();int split=url.indexOf(Edition.SEP);
  if(split<0)return a;
  SAnime copy=SAnime.Companion.create();copy.setUrl(url.substring(0,split));copy.setTitle(a.getTitle());return copy;
 }
 private Edition identify(String query){
  SharedPreferences prefs=getSourcePreferences();
  String aliases=prefs.getString(ALIAS,"");
  Edition local=Edition.resolve(query,aliases);
  if(!auto()||local.group.equals("all")||Edition.index.containsKey(Titles.key(query))||!Titles.query(query,aliases).equals(Titles.query(query,"")))return local;
  Live l=Lookup.find(prefs,query.trim(),0,prefs.getBoolean("plus_live",true));
  if(l==null||l.searches.isEmpty())return local;
  for(String n:l.names){
   Edition known=Edition.index.get(Titles.key(n));
   if(known!=null&&l.confidence(Live.norm(n))==4)return known;
  }
  Edition e=new Edition(l.searches.iterator().next(),"live"+l.id);e.live=l;return e;
 }
 public Request searchAnimeRequest(int page,String query,AnimeFilterList filters){
  Catalog.load();
  Edition choice=identify(query);
  return tagged(super.searchAnimeRequest(page,choice.base,filters),choice);
 }
 protected AnimesPage searchAnimeParse(Response response){
  Edition choice=selection(response);
  AnimesPage result=super.searchAnimeParse(response);
  if(choice==null||choice.base.isEmpty())return result;
  LinkedHashSet<String> candidates=new LinkedHashSet<>();
  candidates.add(choice.base);
  if(choice.live!=null)candidates.addAll(choice.live.searches);
  int attempts=0;
  AnimesPage first=result;
  for(String candidate:candidates){
   if(++attempts>4)break;
   if(attempts>1){
    try{
     Response alt=getClient().newCall(super.searchAnimeRequest(1,candidate,null)).execute();
     try{if(alt.code()!=200)break;result=super.searchAnimeParse(alt);}finally{alt.close();}
    }catch(Exception ignored){break;}
   }
   for(SAnime anime:result.getAnimes()){
    if(Live.norm(anime.getTitle()).equals(Live.norm(candidate))||choice.live==null&&result.getAnimes().size()==1){
     anime.setUrl(clean(anime).getUrl()+Edition.SEP+choice.code);
     if(result.getAnimes().size()>1&&choice.live!=null)return new AnimesPage(Collections.singletonList(anime),false);
     return result;
    }
   }
  }
  result=choice.live==null?first:new AnimesPage(Collections.emptyList(),false);
  return result;
 }
 public String getAnimeUrl(SAnime anime){return super.getAnimeUrl(clean(anime));}
 public Request animeDetailsRequest(SAnime anime){
  String url=anime.getUrl();int index=url.indexOf(Edition.SEP);
  if(index<0){
   Request req=super.animeDetailsRequest(anime);
   if(url.contains("?season=")||!auto())return req;
   Catalog.load();
   Edition inferred=identify(anime.getTitle());
   return tagged(req,inferred);
  }
  String code=url.substring(index+Edition.SEP.length());
  if(!code.matches("[a-zA-Z0-9+]{1,90}(~[0-9]{1,5}-[0-9]{1,5})?"))code="all";
  Edition e=new Edition(anime.getTitle(),code);
  if(code.matches("live[0-9]{1,8}")&&auto()){
   SharedPreferences prefs=getSourcePreferences();
   e.live=Lookup.find(prefs,"",Integer.parseInt(code.substring(4)),prefs.getBoolean("plus_live",true));
   if(e.live==null)e=new Edition(anime.getTitle(),"all");
  }
  return tagged(super.animeDetailsRequest(clean(anime)),e);
 }
 protected SAnime animeDetailsParse(Response r){
  Edition e=selection(r); SAnime a=super.animeDetailsParse(r);
  if(e!=null)a.setUrl(a.getUrl()+Edition.SEP+e.code);
  return a;
 }
 protected List<SEpisode> episodeListParse(Response response){
  Edition choice=auto()?selection(response):null;
  List<SEpisode> episodes;
  try{
   EpisodeData.selected.set(choice);
   episodes=super.episodeListParse(response);
   accepted(this,episodes);
   if(choice!=null&&choice.live!=null)episodes=EpisodeData.trim(episodes,choice.live);
   EpisodeData.enrich(episodes,getSourcePreferences().getBoolean("plus_air",true));
  }finally{EpisodeData.series.remove();EpisodeData.selected.remove();}
  boolean compact=getSourcePreferences().getBoolean(SHORT,true);
  List<SEpisode> out=new ArrayList<>();Set<String> seen=new HashSet<>();
  String language=getSourcePreferences().getString("tomato_language","Todos");
  for(SEpisode e:episodes){
   if(choice!=null&&!choice.accepts(e.getEpisode_number()))continue;
   String group=e.getScanlator();
   String raw=e.getName()==null?"":e.getName();
   if(group!=null&&group.contains(" • ")){
    String marker=raw.contains("(Dublado)")?"Dublado":raw.contains("(Legendado)")?"Legendado":null;
    if(marker!=null){
     group=marker+group.substring(group.indexOf(" • "));e.setScanlator(group);
     if(!language.equals("Todos")&&!language.equals(marker))continue;
    }
   }
   if(e.getUrl()!=null&&!e.getUrl().isEmpty()&&!seen.add(e.getUrl()+"|"+group))continue;
   String name=Titles.episode(e.getName(),group,e.getEpisode_number());
   name=name.replace("(Dublado)","").replace("(Legendado)","").replace("•  ","• ").trim();
   if(!compact)name="Ep. "+e.getEpisode_number()+" • "+name;
   e.setName(name);out.add(e);
  }
  if(!out.isEmpty())SeasonLabel.attach();
  return out;
 }
}
