# Requires llvm-tools-preview and target x86_64-pc-windows-msvc.
from pathlib import Path
import subprocess, os, json
root=Path(__file__).resolve().parents[1]
project=root
target=root/'target/coverage-windows';target.mkdir(parents=True,exist_ok=True)
for old_profile in target.glob('*.profraw'): old_profile.unlink()
env=os.environ.copy();env.update(CARGO_INCREMENTAL='0',CARGO_TARGET_DIR=str(target),RUSTFLAGS='-C instrument-coverage',LLVM_PROFILE_FILE=str(target/'%p-%m.profraw'))
p=subprocess.run(['cargo','test','--offline','--target','x86_64-pc-windows-msvc','--manifest-path',str(project/'Cargo.toml'),'--message-format=json'],env=env,capture_output=True,text=True,encoding='utf-8',errors='replace')
(root/'rust-coverage-test.log').write_text(p.stderr+'\n'+p.stdout,encoding='utf-8')
if p.returncode: raise RuntimeError(p.stderr)
objects=[]
for line in p.stdout.splitlines():
 try: item=json.loads(line)
 except ValueError: continue
 if item.get('reason')=='compiler-artifact' and item.get('executable') and item.get('profile',{}).get('test'):
  objects.append(item['executable'])
print('Test binaries',len(objects),flush=True)
demo=target/'x86_64-pc-windows-msvc/debug/lab3_demo.exe'
subprocess.run([str(demo),'coverage-data'],cwd=root,env=env,check=True,capture_output=True)
objects.append(str(demo))
sysroot=subprocess.check_output(['rustc','--print','sysroot'],text=True).strip()
host = next(line.split(': ',1)[1] for line in subprocess.check_output(['rustc','-vV'],text=True).splitlines() if line.startswith('host: '))
bin=Path(sysroot)/'lib/rustlib'/host/'bin'
prof=target/'merged.profdata'
subprocess.run([str(bin/'llvm-profdata.exe'),'merge','-sparse',*[str(x) for x in target.glob('*.profraw')],'-o',str(prof)],check=True)
args=[str(bin/'llvm-cov.exe'),'report',objects[0],*[v for x in objects[1:] for v in ['-object',x]],'-instr-profile='+str(prof),'-ignore-filename-regex=tests[/\\\\]|/rustc/|library[/\\\\]']
summary=subprocess.check_output(args,text=True,encoding='utf-8',errors='replace')
(root/'rust-coverage-summary.txt').write_text(summary,encoding='utf-8');print(summary,flush=True)
out=project/'coverage';out.mkdir(exist_ok=True)
(out/'summary.txt').write_text(summary,encoding='utf-8')
args[1]='show';args+=['-format=html','-show-line-counts-or-regions']
args += ['-output-dir='+str(out)]
subprocess.run(args,check=True)
print('HTML report created',flush=True)
