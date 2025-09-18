import jenkins.model.*
import hudson.model.*

def instance = Jenkins.getInstance()
def pm = instance.getPluginManager()
def uc = instance.getUpdateCenter()

def pluginsFile = new File('/usr/share/jenkins/ref/plugins.txt')
if (pluginsFile.exists()) {
  pluginsFile.eachLine { line ->
    def plugin = line.trim()
    if (!plugin || plugin.startsWith('#')) return
    def (shortName, version) = plugin.contains(':') ? plugin.split(':') : [plugin, null]
    if (pm.getPlugin(shortName) == null) {
      def p = uc.getPlugin(shortName)
      if (p != null) {
        def installFuture = version ? p.deploy(true, version) : p.deploy(true)
        installFuture.get()
      }
    }
  }
  instance.save()
}

