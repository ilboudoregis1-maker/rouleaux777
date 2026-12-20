import glob
p = glob.glob("android/app/build.gradle*")[0]
s = open(p).read()
if p.endswith(".kts"):
    blk = '''    signingConfigs {
        create("release") {
            storeFile = file("7apps.jks")
            storePassword = System.getenv("KS_PASS")
            keyAlias = System.getenv("KS_ALIAS")
            keyPassword = System.getenv("KS_KEYPASS")
        }
    }
'''
    s = s.replace('signingConfigs.getByName("debug")', 'signingConfigs.getByName("release")')
else:
    blk = '''    signingConfigs {
        release {
            storeFile file("7apps.jks")
            storePassword System.getenv("KS_PASS")
            keyAlias System.getenv("KS_ALIAS")
            keyPassword System.getenv("KS_KEYPASS")
        }
    }
'''
    s = s.replace("signingConfigs.debug", "signingConfigs.release")
assert "    buildTypes {" in s
s = s.replace("    buildTypes {", blk + "    buildTypes {", 1)
open(p, "w").write(s)
print("patched", p)
