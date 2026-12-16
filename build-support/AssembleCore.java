import brut.androlib.smali.SmaliBuilder;
import com.android.tools.smali.dexlib2.Opcodes;
import com.android.tools.smali.dexlib2.writer.builder.DexBuilder;
import com.android.tools.smali.dexlib2.writer.io.FileDataStore;
import java.nio.file.*;
import java.util.*;
import java.util.stream.*;

/** Assembles the editable core sources with Apktool's bundled Smali compiler. */
public final class AssembleCore {
 public static void main(String[] args)throws Exception {
  if(args.length!=2)throw new IllegalArgumentException("Expected source directory and output DEX path");
  Path source=Paths.get(args[0]),output=Paths.get(args[1]);
  List<Path> files;
  try(Stream<Path> paths=Files.walk(source)){
   files=paths.filter(p->p.toString().endsWith(".smali")).sorted().collect(Collectors.toList());
  }
  if(files.isEmpty())throw new IllegalStateException("No core Smali sources found");
  DexBuilder dex=new DexBuilder(new Opcodes(24));
  SmaliBuilder compiler=new SmaliBuilder(24);
  for(Path file:files)if(!compiler.buildFile(file.toFile(),dex))throw new IllegalStateException("Assembly failed for "+file);
  Files.createDirectories(output.toAbsolutePath().getParent());
  FileDataStore store=new FileDataStore(output.toFile());
  try{dex.writeTo(store);}finally{store.raf.close();}
  System.out.println("Assembled "+files.size()+" core source files");
 }
}
