import subprocess as sp,os,pathlib,zipfile,sys,shutil
import xml.etree.ElementTree as ET
P=pathlib.Path
os.chdir(P(__file__).resolve().parent)
def run(*a):sp.run(list(map(str,a)),check=True)
import argparse
parser=argparse.ArgumentParser(description='Compile the extension using a local Android SDK.')
parser.add_argument('--build-tools',type=P,required=True,help='Android build-tools directory')
parser.add_argument('--android-jar',type=P,required=True,help='Android platform android.jar')
parser.add_argument('--keystore',type=P,help='Optional signing keystore, never tracked in Git')
parser.add_argument('--key-alias',default='release',help='Alias inside the optional keystore')
args=parser.parse_args()
sdk=args.build_tools.resolve()
android=args.android_jar.resolve()
if args.keystore and not os.environ.get('APK_STORE_PASSWORD'):
 parser.error('Set APK_STORE_PASSWORD in the environment to sign an APK.')

stubs_path=P('stubs').resolve()
assert stubs_path.parent==P.cwd().resolve()
if stubs_path.exists():shutil.rmtree(stubs_path)
base='eu.kanade.tachiyomi.animesource'
def stub(package,name,body):
 p=P('stubs',package.replace('.','/'),name+'.java')
 p.parent.mkdir(parents=True,exist_ok=True)
 p.write_text('package '+package+'; public '+body)
import hashlib,json,urllib.request
deps=P('.build-deps');deps.mkdir(exist_ok=True)
dependency_jars=[]
for dep in json.loads(P('build-support/dependencies.json').read_text(encoding='utf8')):
 if dep.get('scope')=='test':continue
 path=deps/dep['name']
 if not path.exists():
  print('Downloading compile-only dependency',dep['name'])
  with urllib.request.urlopen(dep['url'],timeout=60) as response:path.write_bytes(response.read())
 if hashlib.sha256(path.read_bytes()).hexdigest()!=dep['sha256']:
  raise RuntimeError('Dependency checksum mismatch: '+dep['name'])
 dependency_jars.append(str(path))
pkg='eu.kanade.tachiyomi.animeextension.pt.tomatobr'
prefs='androidx.preference'
stub(prefs,'Preference','class Preference {public Preference(android.content.Context c){} public Preference(){} public void setKey(String s){} public void setTitle(CharSequence s){} public void setSummary(CharSequence s){} public void setDefaultValue(Object v){} public void setPersistent(boolean v){} public interface OnPreferenceChangeListener{boolean onPreferenceChange(Preference p,Object v);} public interface OnPreferenceClickListener{boolean onPreferenceClick(Preference p);}public void setOnPreferenceChangeListener(OnPreferenceChangeListener l){}public void setOnPreferenceClickListener(OnPreferenceClickListener l){} }')
stub(prefs,'PreferenceScreen','class PreferenceScreen {public android.content.Context getContext(){return null;} public boolean addPreference(Preference p){return true;} }')
stub(prefs,'EditTextPreference','class EditTextPreference extends Preference {public EditTextPreference(android.content.Context c){}public interface OnBindEditTextListener {void onBindEditText(android.widget.EditText t);}public void setOnBindEditTextListener(OnBindEditTextListener l){} }')
stub(prefs,'SwitchPreferenceCompat','class SwitchPreferenceCompat extends Preference {public SwitchPreferenceCompat(android.content.Context c){}}')
stub(prefs,'ListPreference','class ListPreference extends Preference {public ListPreference(android.content.Context c){}public void setEntries(CharSequence[] s){}public void setEntryValues(CharSequence[] s){}public void setValue(String s){}public void setUseSimpleSummaryProvider(boolean b){}}')
stub(base,'ConfigurableAnimeSource','interface ConfigurableAnimeSource {void setupPreferenceScreen(androidx.preference.PreferenceScreen s);}')
stub(base+'.online','AnimeHttpSource','class AnimeHttpSource {public okhttp3.OkHttpClient getClient(){return null;}public long getId(){return 0;} public okhttp3.Headers getHeaders(){return null;} protected okhttp3.Headers.Builder headersBuilder(){return null;}}')
stub(base+'.model','AnimeFilterList','class AnimeFilterList {}')
stub(base+'.model','SEpisode','interface SEpisode {Companion Companion=null;class Companion{public SEpisode create(){return null;}}String getName();String getUrl();String getScanlator();float getEpisode_number();void setName(String s);void setUrl(String s);void setEpisode_number(float n);void setScanlator(String s);void setDate_upload(long n);long getDate_upload();}')
stub(base+'.model','SAnime','interface SAnime {Companion Companion=null;class Companion{public SAnime create(){return null;}}String getUrl();String getTitle();String getDescription();String getThumbnail_url();void setUrl(String s);void setTitle(String s);void setDescription(String s);void setThumbnail_url(String s);void setGenre(String s);void setStatus(int n);void setInitialized(boolean b);}')
stub(base+'.model','AnimesPage','class AnimesPage {public AnimesPage(java.util.List<SAnime> a,boolean b){}public java.util.List<SAnime> getAnimes(){return null;}public boolean getHasNextPage(){return false;}}')
stub(base+'.model','Video','class Video {public Video(String url,String quality,String videoUrl,android.net.Uri uri,okhttp3.Headers headers){}public String getQuality(){return null;}}')
for p in ['out','dex','api']:
 target=P(p).resolve()
 assert target.parent==P.cwd().resolve()
 if target.exists():shutil.rmtree(target)
 P(p).mkdir()
run('javac','--release',8,'-cp',os.pathsep.join([str(android)]+dependency_jars),'-d','api',*P('stubs').rglob('*.java'))
run('javac','-encoding','UTF-8','--release',8,'-cp',os.pathsep.join([str(android),'api']+dependency_jars),'-d','out',*P('.').glob('*.java'),*P('core/java').rglob('*.java'))
run('java','-cp',sdk/'lib/d8.jar','com.android.tools.r8.D8','--min-api','24','--lib',android,'--classpath','api',*[item for jar in dependency_jars for item in ['--classpath',jar]],'--output','dex',*P('out').rglob('*.class'))
run(sdk/'aapt.exe','package','-f','-M','AndroidManifest.xml','-S','res','-I',android,'-F','base.apk')
with zipfile.ZipFile('base.apk','a') as z:
 z.write('dex/classes.dex','classes.dex')
 for asset in ['titles.tsv','LICENSE-data.txt','air.json','seasons.json','editions.tsv']:z.write(asset,'assets/'+asset,compress_type=zipfile.ZIP_DEFLATED)
run(sdk/'zipalign.exe','-f','4','base.apk','aligned.apk')
version=ET.parse('AndroidManifest.xml').getroot().get('{http://schemas.android.com/apk/res/android}versionName')
apk='Tomato-BR-Plus-'+version+'.apk'
sign=['java','-jar',sdk/'lib/apksigner.jar']
if args.keystore:
 run(*sign,'sign','--ks',args.keystore.resolve(),'--ks-key-alias',args.key_alias,'--ks-pass','env:APK_STORE_PASSWORD','--out',apk,'aligned.apk')
 run(*sign,'verify',apk)
else:
 shutil.copyfile('aligned.apk',apk.replace('.apk','-unsigned.apk'))
 print('Unsigned APK created. Supply --keystore and --key-alias to sign a local build.')
