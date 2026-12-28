"""Stamp a Godot Windows export with the original icon and version metadata."""
import argparse, subprocess
from pathlib import Path
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument("--rcedit",required=True)
args=parser.parse_args()
exe=root/"build"/"InfiniteTower.exe"
if not exe.is_file(): raise SystemExit("Export build/InfiniteTower.exe first")
subprocess.run([args.rcedit,str(exe),"--set-icon",str(root/"assets"/"tower.ico"),
    "--set-file-version","1.0.0","--set-product-version","1.0.0",
    "--set-version-string","CompanyName","B D Chandan Behera",
    "--set-version-string","ProductName","The Infinite Tower",
    "--set-version-string","FileDescription","The Infinite Tower"],check=True)
print("Windows metadata updated")
