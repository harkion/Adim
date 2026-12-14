"""Generate a disposable XCUITest project outside the checkout."""
from pathlib import Path
import json, subprocess, shutil, sys
d=Path(sys.argv[1])
d.mkdir()
for pat in ['*.swift','*.plist','*.entitlements','*.json','Adim.xcodeproj','Assets.xcassets','Content','Artwork','AdimWidgets']:
    for f in Path.cwd().glob(pat):
        (shutil.copytree if f.is_dir() else shutil.copy)(f,d/f.name)
shutil.copy('Tests/TapAudit.swift',d)
p=d/'Adim.xcodeproj/project.pbxproj'
obj=json.loads(subprocess.check_output(['plutil','-convert','json','-o','-',str(p)]))
o=obj['objects']
root=o[obj['rootObject']]
app=next(k for k,v in o.items() if v.get('productType')=='com.apple.product-type.application')
def add(isa,**kw):
    k=f'ABCD{len(o):020X}'
    o[k]=dict(isa=isa,**kw)
    return k
for v in list(o.values()):
    b=v.get('buildSettings',{})
    if 'PRODUCT_BUNDLE_IDENTIFIER' in b:
        b['PRODUCT_BUNDLE_IDENTIFIER']=b['PRODUCT_BUNDLE_IDENTIFIER'].replace('com.adim.language','com.adim.audit')
src=add('PBXFileReference',path='TapAudit.swift',sourceTree='SOURCE_ROOT',lastKnownFileType='sourcecode.swift')
o[root['mainGroup']]['children'].append(src)
prod=add('PBXFileReference',path='TapAudit.xctest',sourceTree='BUILT_PRODUCTS_DIR',explicitFileType='wrapper.cfbundle')
o[root['mainGroup']]['children'].append(prod)
phase=add('PBXSourcesBuildPhase',files=[add('PBXBuildFile',fileRef=src)],buildActionMask=2147483647,runOnlyForDeploymentPostprocessing=0)
cfg=add('XCConfigurationList',buildConfigurations=[add('XCBuildConfiguration',name=n,buildSettings=dict(PRODUCT_NAME='TapAudit',PRODUCT_BUNDLE_IDENTIFIER='com.adim.audit.tests',GENERATE_INFOPLIST_FILE='YES',TEST_TARGET_NAME='Adim',SWIFT_VERSION='5.0',IPHONEOS_DEPLOYMENT_TARGET='17.0',TARGETED_DEVICE_FAMILY='1,2',SDKROOT='iphoneos')) for n in ('Debug','Release')],defaultConfigurationName='Debug')
target=add('PBXNativeTarget',name='TapAudit',productName='TapAudit',productType='com.apple.product-type.bundle.ui-testing',productReference=prod,buildConfigurationList=cfg,buildRules=[],buildPhases=[phase],dependencies=[add('PBXTargetDependency',target=app)])
root['targets'].append(target)
import plistlib
p.write_bytes(plistlib.dumps(obj))
s=p.parent/'xcshareddata/xcschemes/TapAudit.xcscheme'
s.parent.mkdir(parents=True,exist_ok=True)
ref=f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{target}" BuildableName="TapAudit.xctest" BlueprintName="TapAudit" ReferencedContainer="container:Adim.xcodeproj"/>'
s.write_text(f'<Scheme version="1.7"><BuildAction buildImplicitDependencies="YES"><BuildActionEntries><BuildActionEntry buildForTesting="YES">{ref}</BuildActionEntry></BuildActionEntries></BuildAction><TestAction buildConfiguration="Debug"><Testables><TestableReference skipped="NO">{ref}</TestableReference></Testables></TestAction></Scheme>')
# Reset only the disposable audit bundle so repeated tests start at line one.
entry=d/'AdimApp.swift'
entry.write_text(entry.read_text().replace('LearningStore()', '''{
        if Bundle.main.bundleIdentifier == "com.adim.audit" {
            UserDefaults.standard.removePersistentDomain(forName: "com.adim.audit")
        }
        return LearningStore()
    }()''',1))
