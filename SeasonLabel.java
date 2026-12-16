package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import android.app.Activity;
import android.content.Context;
import android.content.ContextWrapper;
import android.os.*;
import android.view.View;
import android.view.inspector.WindowInspector;
import java.lang.reflect.*;
import java.util.List;

// Dantotsu 3.2.2 updates the episode list without publishing the new Compose header.
final class SeasonLabel implements InvocationHandler {
 private final Object original,adapter,ui;
 private SeasonLabel(Object original,Object adapter,Object ui){
  this.original=original; this.adapter=adapter; this.ui=ui;
 }
 static void attach(){
  if(Build.VERSION.SDK_INT<29||!"ani.dantotsu".equals(android.app.Application.getProcessName()))return;
  Handler h=new Handler(Looper.getMainLooper());
  h.post(new Runnable(){
   int retries=0;
   public void run(){
    if(!bind()&&retries++<5)h.postDelayed(this,100L*retries);
   }
  });
 }
 private static Object get(Object obj,String method)throws Exception{
  return obj.getClass().getMethod(method).invoke(obj);
 }
 private static Object field(Object obj,String name)throws Exception{
  Field f=obj.getClass().getDeclaredField(name);f.setAccessible(true);return f.get(obj);
 }
 private static boolean tomato(Object ui)throws Exception{
  return "Tomato BR Plus".equalsIgnoreCase(String.valueOf(get(ui,"getSourceText")).trim());
 }
 private static boolean bind(){
  try{
   for(View root:WindowInspector.getGlobalWindowViews()){
    View content=root.findViewById(android.R.id.content);
    if(content==null)continue;
    Context ctx=content.getContext();
    while(ctx instanceof ContextWrapper && !(ctx instanceof Activity))ctx=((ContextWrapper)ctx).getBaseContext();
    if(ctx==null||!"ani.dantotsu.media.MediaDetailsActivity".equals(ctx.getClass().getName()))continue;
    Activity a=(Activity)ctx;
    if(a.isDestroyed()||a.isFinishing()||!root.isShown())continue;
    Object fm=get(a,"getSupportFragmentManager");
    List<?> fragments;
    try{fragments=(List<?>)get(fm,"getFragments");}
    catch(NoSuchMethodException missing){
     // The 3.2.2 release inlines FragmentManager.getFragments().
     fragments=(List<?>)get(fm.getClass().getField("mFragmentStore").get(fm),"getFragments");
    }
    for(Object fragment:fragments){
     if(fragment==null||!"ani.dantotsu.media.anime.AnimeWatchFragment".equals(fragment.getClass().getName()))continue;
     Object adapter=field(fragment,"headerAdapter");
     if(adapter==null)continue;
     Object ui=field(adapter,"ui");
     Object listener=get(adapter,"getScanlatorSelectionListener");
     if(!tomato(ui))continue;
     if(listener!=null&&Proxy.isProxyClass(listener.getClass())&&Proxy.getInvocationHandler(listener) instanceof SeasonLabel)return true;
     if(listener!=fragment)continue;
     Class<?> type=adapter.getClass().getMethod("getScanlatorSelectionListener").getReturnType();
     Object bridge=Proxy.newProxyInstance(type.getClassLoader(),new Class<?>[]{type},new SeasonLabel(listener,adapter,ui));
     adapter.getClass().getMethod("setScanlatorSelectionListener",type).invoke(adapter,bridge);
     return true;
    }
   }
  }catch(Exception|LinkageError ignored){}
  return false;
 }
 public Object invoke(Object proxy,Method method,Object[] args)throws Throwable{
  if(method.getDeclaringClass()==Object.class){
   if(method.getName().equals("equals"))return proxy==args[0];
   if(method.getName().equals("hashCode"))return System.identityHashCode(proxy);
   return "SeasonLabel";
  }
  Object result;
  try{result=method.invoke(original,args);}catch(InvocationTargetException e){throw e.getCause();}
  if("onScanlatorsSelected".equals(method.getName())){
   try{
    if(tomato(ui)){
     List<?> names=(List<?>)get(ui,"getScanlatorNames");
     List<?> options=(List<?>)get(adapter,"getOptions");
     List<?> hidden=(List<?>)get(adapter,"getHiddenScanlators");
     if(names.size()!=options.size()+1)return result;
     int selected=0;
     if(!hidden.isEmpty()){
      for(int i=0;i<options.size();i++)if(!hidden.contains(options.get(i))){selected=i+1;break;}
     }
     ui.getClass().getMethod("setScanlatorText",String.class).invoke(ui,names.get(selected));
    }
   }catch(Exception|LinkageError ignored){}
  }
  return result;
 }
}
