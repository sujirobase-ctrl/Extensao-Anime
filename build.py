import subprocess as sp,os,pathlib,zipfile,sys,shutil
P=pathlib.Path
os.chdir(P(__file__).resolve().parent)
def run(*a):sp.run(list(map(str,a)),check=True)
import argparse
parser=argparse.ArgumentParser(description='Compile the extension using a local Android SDK.')
parser.add_argument('--build-tools',type=P,required=True,help='Android build-tools directory')
parser.add_argument('--android-jar',type=P,required=True,help='Android platform android.jar')
parser.add_argument('--keystore',type=P,help='Optional signing keystore, never tracked in Git')
parser.add_argument('--key-alias',default='release',help='Alias inside the optional keystore')
parser.add_argument('--apktool',type=P,required=True,help='Apktool 3.0.3 JAR providing the Smali compiler, SHA-256 is checked')
args=parser.parse_args()
sdk=args.build_tools.resolve()
android=args.android_jar.resolve()
if args.keystore and not os.environ.get('APK_STORE_PASSWORD'):
 parser.error('Set APK_STORE_PASSWORD in the environment to sign an APK.')

base='eu.kanade.tachiyomi.animesource'
def stub(package,name,body):
 p=P('stubs',package.replace('.','/'),name+'.java')
 p.parent.mkdir(parents=True,exist_ok=True)
 p.write_text('package '+package+'; public '+body)
import hashlib
tool=args.apktool.resolve()
if hashlib.sha256(tool.read_bytes()).hexdigest()!='dbf930b076c6b9be08d57c449cacefc3bdd6b71ebd59b3066fc0e1f5b14f9423':
 parser.error('Expected the pinned Apktool 3.0.3 JAR')
for folder in ['core-out','build-support-out']:
 target=P(folder).resolve()
 assert target.parent==P.cwd().resolve()
 if target.exists():shutil.rmtree(target)
 target.mkdir()
run('javac','-encoding','UTF-8','--release',8,'-cp',tool,'-d','build-support-out','build-support/AssembleCore.java')
run('java','-cp','build-support-out'+os.pathsep+str(tool),'AssembleCore','core/smali','core-out/classes.dex')
pkg='eu.kanade.tachiyomi.animeextension.pt.tomatobr'
prefs='androidx.preference'
stub(prefs,'Preference','class Preference {public void setKey(String s){} public void setTitle(CharSequence s){} public void setSummary(CharSequence s){} public void setDefaultValue(Object v){} public interface OnPreferenceChangeListener{boolean onPreferenceChange(Preference p,Object v);} public void setOnPreferenceChangeListener(OnPreferenceChangeListener l){} }')
stub(prefs,'PreferenceScreen','class PreferenceScreen {public android.content.Context getContext(){return null;} public boolean addPreference(Preference p){return true;} }')
for t in ['EditTextPreference','SwitchPreferenceCompat']:
 stub(prefs,t,'class '+t+' extends Preference {public '+t+'(android.content.Context c){}}')
for t in ['Request','Response']:stub('okhttp3',t,'class '+t+' {}')
stub(base+'.model','AnimeFilterList','class AnimeFilterList {}')
stub(base+'.model','SEpisode','interface SEpisode {String getName(); String getUrl(); String getScanlator(); float getEpisode_number(); void setName(String n); void setScanlator(String s); void setDate_upload(long x); long getDate_upload();}')
stub(pkg,'TomatoBR','class TomatoBR {public String getAnimeUrl(eu.kanade.tachiyomi.animesource.model.SAnime a){return null;} public okhttp3.Request animeDetailsRequest(eu.kanade.tachiyomi.animesource.model.SAnime a){return null;} protected eu.kanade.tachiyomi.animesource.model.SAnime animeDetailsParse(okhttp3.Response r){return null;} public okhttp3.OkHttpClient getClient(){return null;} protected eu.kanade.tachiyomi.animesource.model.AnimesPage searchAnimeParse(okhttp3.Response r){return null;} protected okhttp3.Request episodeListRequest(eu.kanade.tachiyomi.animesource.model.SAnime a){return null;} public void setupPreferenceScreen(androidx.preference.PreferenceScreen s){} public android.content.SharedPreferences getSourcePreferences(){return null;} public okhttp3.Request searchAnimeRequest(int p,String q,eu.kanade.tachiyomi.animesource.model.AnimeFilterList f){return null;} protected java.util.List<eu.kanade.tachiyomi.animesource.model.SEpisode> episodeListParse(okhttp3.Response r){return null;} }')

stub(base+'.model','SAnime','interface SAnime {Companion Companion=null; class Companion {public SAnime create(){return null;}} void setUrl(String s); void setTitle(String s); String getTitle();String getUrl();}')
stub(base+'.model','AnimesPage','class AnimesPage {public java.util.List<SAnime> getAnimes(){return null;}}')
stub('okhttp3','Response','class Response {public Request request(){return null;} public int code(){return 0;} public ResponseBody peekBody(long bytes){return null;}public void close(){}}')
stub('okhttp3','OkHttpClient','class OkHttpClient {public Call newCall(Request r){return null;}}')
stub('okhttp3','ResponseBody','class ResponseBody {public String string(){return null;}}')
stub('okhttp3','Call' ,'interface Call {Response execute() throws java.io.IOException;}')
stub('okhttp3','Request','class Request {public Object tag(Class cls){return null;} public Builder newBuilder(){return null;} public static class Builder{public Builder tag(Class c,Object t){return this;} public Request build(){return null;}}}')
stub(pkg,'TomatoSession','class TomatoSession {public static void renewed(android.content.Context c,android.content.SharedPreferences p){}}')
stub(pkg,'TitleMatcher','class TitleMatcher {public static int seasonLabel(String s){return 0;}}')
stub(base+'.model','AnimesPage','class AnimesPage {public AnimesPage(java.util.List<SAnime> a,boolean b){} public java.util.List<SAnime> getAnimes(){return null;} public boolean getHasNextPage(){return false;}}')
for p in ['out'  ,'dex','api']:
 target=P(p).resolve()
 assert target.parent==P.cwd().resolve()
 if target.exists():shutil.rmtree(target)
 P(p).mkdir()
run('javac','--release',8,'-cp',android,'-d','api',*P('stubs').rglob('*.java'))
run('javac','-encoding','UTF-8','--release',8,'-cp',str(android)+os.pathsep+'api','-d','out',*P('.').glob('*.java'))
run('java','-cp',sdk/'lib/d8.jar','com.android.tools.r8.D8','--min-api','24','--lib',android,'--classpath','api','--output','dex','core-out/classes.dex',*P('out').rglob('*.class'))
run(sdk/'aapt.exe','package','-f','-M','AndroidManifest.xml','-S','res','-I',android,'-F','base.apk')
with zipfile.ZipFile('base.apk','a') as z:
 z.write('dex/classes.dex','classes.dex')
 for asset in ['titles.tsv','LICENSE-data.txt','air.json','seasons.json','editions.tsv']:z.write(asset,'assets/'+asset,compress_type=zipfile.ZIP_DEFLATED)
run(sdk/'zipalign.exe','-f','4','base.apk','aligned.apk')
apk='Tomato-BR-Plus-V1.apk'
sign=['java','-jar',sdk/'lib/apksigner.jar']
if args.keystore:
 run(*sign,'sign','--ks',args.keystore.resolve(),'--ks-key-alias',args.key_alias,'--ks-pass','env:APK_STORE_PASSWORD','--out','Tomato-BR-Plus-V1.apk','aligned.apk')
 run(*sign,'verify','Tomato-BR-Plus-V1.apk')
else:
 shutil.copyfile('aligned.apk','Tomato-BR-Plus-V1-unsigned.apk')
 print('Unsigned APK created. Supply --keystore and --key-alias to sign a local build.')
