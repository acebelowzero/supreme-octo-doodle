import java.nio.file.*

def dir = new File('/docker-entrypoint.d')
if (dir.exists() && dir.isDirectory()) {
  dir.listFiles(new FilenameFilter() {
    boolean accept(File d, String name) { name ==~ /.+\.sh/ }
  }).sort{ it.name }.each { f ->
    println "[init] Executing ${f.getAbsolutePath()}"
    def p = new ProcessBuilder("bash", f.getAbsolutePath())
      .redirectErrorStream(true)
      .start()
    p.inputStream.eachLine { println "[init] $it" }
    int code = p.waitFor()
    if (code != 0) {
      println "[init] Script ${f.name} exited with code ${code}"
    }
  }
}

