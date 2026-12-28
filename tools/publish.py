"""Publish the verified private repository and release using the local Git credential manager."""
import argparse, hashlib, json, os, subprocess, urllib.error, urllib.parse, urllib.request
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
OWNER="usernotfound444"
REPO="InfiniteTower"
API="https://api.github.com"
def git(*args, capture=False):
    return subprocess.run(["git",*args],cwd=ROOT,check=True,text=True,
        stdout=subprocess.PIPE if capture else None,stderr=subprocess.PIPE if capture else None)
def credential():
    env=os.environ.copy()
    env.update(GIT_TERMINAL_PROMPT="0",GCM_INTERACTIVE="never")
    p=subprocess.run(["git","credential","fill"],input="protocol=https\nhost=github.com\n\n",
        text=True,capture_output=True,env=env,check=True)
    fields=dict(line.split("=",1) for line in p.stdout.splitlines() if "=" in line)
    if not fields.get("password"): raise SystemExit("GitHub login required. Use an authorized interactive GitHub login.")
    return fields["password"]
TOKEN=""
def request(url,method="GET",body=None,content_type="application/json"):
    if not url.startswith(("https://api.github.com/","https://uploads.github.com/")):
        raise SystemExit("Unexpected GitHub API host")
    data=json.dumps(body).encode() if isinstance(body,dict) else body
    req=urllib.request.Request(url,data=data,method=method,headers={
        "Authorization":"Bearer "+TOKEN,"Accept":"application/vnd.github+json",
        "User-Agent":"InfiniteTower-release","X-GitHub-Api-Version":"2022-11-28",
        "Content-Type":content_type})
    with urllib.request.urlopen(req,timeout=180) as r:
        raw=r.read()
        return json.loads(raw) if raw else None
def maybe(url):
    try: return request(url)
    except urllib.error.HTTPError as e:
        if e.code==404: return None
        raise
class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self,*args,**kwargs): return None
def remote_digest(asset_id):
    url=API+"/repos/"+OWNER+"/"+REPO+"/releases/assets/"+str(asset_id)
    req=urllib.request.Request(url,headers={"Authorization":"Bearer "+TOKEN,
        "Accept":"application/octet-stream","User-Agent":"InfiniteTower-release"})
    try:
        response=urllib.request.build_opener(NoRedirect).open(req,timeout=180)
    except urllib.error.HTTPError as e:
        if e.code not in (301,302,303,307,308): raise
        target=e.headers["Location"]
        host=urllib.parse.urlsplit(target).hostname or ""
        if not host.endswith(".githubusercontent.com"): raise SystemExit("Unexpected asset host")
        response=urllib.request.urlopen(target,timeout=180)
    h=hashlib.sha256()
    with response:
        for block in iter(lambda:response.read(1024*1024),b""): h.update(block)
    return h.hexdigest()
def main():
    global TOKEN
    parser=argparse.ArgumentParser()
    action=parser.add_mutually_exclusive_group(required=True)
    action.add_argument("--prepare",action="store_true",help="Create the private repository and push source")
    action.add_argument("--publish",action="store_true",help="Push source, tag and release assets")
    args=parser.parse_args()
    zipfile=ROOT/"dist"/"InfiniteTower_1.0.0_Windows_x64.zip"
    sums=ROOT/"dist"/"SHA256SUMS.txt"
    digest=hashlib.sha256(zipfile.read_bytes()).hexdigest()
    if sums.read_text().split()[0]!=digest: raise SystemExit("Checksum mismatch")
    if git("status","--porcelain",capture=True).stdout.strip(): raise SystemExit("Commit the source before publishing")
    TOKEN=credential()
    if request(API+"/user")["login"]!=OWNER: raise SystemExit("Unexpected authenticated GitHub account")
    endpoint=API+"/repos/"+OWNER+"/"+REPO
    repo=maybe(endpoint)
    if repo is None:
        repo=request(API+"/user/repos","POST",{"name":REPO,"private":True,"auto_init":False,
            "description":"An offline endless vertical precision platformer."})
    elif repo["full_name"]!=OWNER+"/"+REPO:
        raise SystemExit("Unexpected repository")
    remotes=git("remote",capture=True).stdout.split()
    url="https://github.com/"+OWNER+"/"+REPO+".git"
    if "origin" in remotes:
        if git("remote","get-url","origin",capture=True).stdout.strip()!=url:
            raise SystemExit("Origin points elsewhere")
    else:
        git("remote","add","origin",url)
    remote=git("ls-remote","origin",capture=True).stdout.strip()
    head=git("rev-parse","HEAD",capture=True).stdout.strip()
    if remote:
        main_refs=[line.split()[0] for line in remote.splitlines() if line.endswith("refs/heads/main")]
        if not main_refs: raise SystemExit("Remote has no main branch. Publication stopped.")
        if main_refs[0]!=head:
            ancestor=subprocess.run(["git","merge-base","--is-ancestor",main_refs[0],head],cwd=ROOT)
            if ancestor.returncode!=0:
                raise SystemExit("Existing remote history differs. Publication stopped without overwriting it.")
    git("push","-u","origin","main")
    if args.prepare:
        print("Source pushed to",repo["html_url"],"commit",head)
        return
    tag=git("tag","--list","v1.0.0",capture=True).stdout.strip()
    if tag:
        if git("rev-parse","v1.0.0^{}",capture=True).stdout.strip()!=head:
            raise SystemExit("Existing tag points to a different commit")
    else: git("tag","-a","v1.0.0","-m","The Infinite Tower 1.0.0")
    git("push","origin","v1.0.0")
    release=maybe(endpoint+"/releases/tags/v1.0.0")
    if release: raise SystemExit("Release already exists. No assets were overwritten.")
    release=request(endpoint+"/releases","POST",{"tag_name":"v1.0.0","name":"The Infinite Tower 1.0.0",
        "body":(ROOT/"RELEASE_NOTES.md").read_text(encoding="utf-8"),"draft":False,"prerelease":True})
    upload=release["upload_url"].split("{",1)[0]
    for file,ctype in [(zipfile,"application/zip"),(sums,"text/plain")]:
        asset=request(upload+"?"+urllib.parse.urlencode({"name":file.name}),"POST",file.read_bytes(),ctype)
        expected=hashlib.sha256(file.read_bytes()).hexdigest()
        if asset["size"]!=file.stat().st_size: raise SystemExit("Asset size mismatch")
        if asset.get("digest") and asset["digest"]!="sha256:"+expected: raise SystemExit("Asset digest mismatch")
        if not asset.get("digest") and remote_digest(asset["id"])!=expected: raise SystemExit("Downloaded asset digest mismatch")
        print("Verified asset",asset["name"],asset["size"],expected)
    verified=request(endpoint)
    released=request(endpoint+"/releases/tags/v1.0.0")
    if {a["name"] for a in released["assets"]}!={zipfile.name,sums.name}: raise SystemExit("Release assets differ")
    print("Repository",verified["html_url"],"branch",verified["default_branch"])
    print("Release",released["html_url"],"commit",head,"tag v1.0.0")
if __name__=="__main__":
    try: main()
    except urllib.error.HTTPError as e: raise SystemExit("GitHub API request failed with HTTP "+str(e.code))
