using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
using System.Linq;
public class Ward {
const int w=939,h=1675;
static int[] raw(Bitmap b,int[] data=null){
var d=b.LockBits(new Rectangle(0,0,w,h),ImageLockMode.ReadWrite,PixelFormat.Format32bppArgb);
if(data==null){data=new int[w*h];Marshal.Copy(d.Scan0,data,0,data.Length);}else Marshal.Copy(data,0,d.Scan0,data.Length);
b.UnlockBits(d);return data;}
static GraphicsPath path(string s){
var p=new GraphicsPath(); float x=0,y=0;
foreach(var a in s.Split('|')){
var t=a.Substring(1).Split(' ').Select(float.Parse).ToArray();
if(a[0]=='M')p.StartFigure();
if(a[0]=='L')p.AddLine(x,y,t[0],t[1]);
if(a[0]=='C')p.AddBezier(x,y,t[0],t[1],t[2],t[3],t[4],t[5]);
x=t[t.Length-2];y=t[t.Length-1];}return p;}
static int[] mask(string s){using(var b=new Bitmap(w,h)){using(var g=Graphics.FromImage(b)){g.SmoothingMode=SmoothingMode.AntiAlias;g.FillPath(Brushes.White,path(s));}return raw(b);}}
static Bitmap bmp(int[] a){var b=new Bitmap(w,h);raw(b,a);return b;}
static void save(Bitmap b,string n){b.Save(n+".png",ImageFormat.Png);}
static void layer(Bitmap b,string n,string s,int[] a){var m=mask(s);for(int y=45;y<278;y++)for(int x=367;x<542;x++)m[y*w+x]=0;for(int i=0;i<m.Length;i++)m[i]=(a[i]&0xffffff)|((int)(((uint)a[i]>>24)*((uint)m[i]>>24)/255)<<24);
using(var l=bmp(m)){var v=raw(b);for(int j=0;j<v.Length;j++){int t=(int)((uint)m[j]>>24);if(t==0){m[j]=0;continue;}int u=(int)((uint)v[j]>>24)*(255-t)/255;int c=(t+u)<<24;for(int k=0;k<24;k+=8)c|=((((m[j]>>k)&255)*t+((v[j]>>k)&255)*u)/(t+u))<<k;v[j]=c;}raw(b,v);raw(l,m);save(l,n);}}
static double sat(double x){return Math.Max(0,Math.Min(1,x));}
static int mix(int a,int b,double f){int p=0;for(int k=0;k<32;k+=8)p|=(int)Math.Round(((a>>k)&255)*(1-f)+((b>>k)&255)*f)<<k;return p;}
public static void Run(){
var old=raw(new Bitmap("../base.png"));
foreach(string n in new[]{"body","base","dressed"}){
var a=raw(new Bitmap(n+".png"));
for(int x=290;x<620;x++)for(int y=265;y<319;y++){
int i=y*w+x;
double v=sat(Math.Max((359-x)/22.0,(x-554)/22.0));
if(y<282 && (x>337&&x<576)) continue;
if(v>0)a[i]=mix(a[i],old[i],v);
}
foreach(int left in new[]{299,549}){
int right=left==299?365:610;
int yl=265,yr=265;while((uint)a[yl*w+left]>>24<125)yl++;while((uint)a[yr*w+right]>>24<125)yr++;
for(int x=left+1;x<right;x++){
double u=(double)(x-left)/(right-left);
double edge=yl+(yr-yl)*u+(left==299?4:1)*u*(1-u)*4;
for(int y=260;y<316;y++){
double h1=yl+y-edge,h2=yr+y-edge;int p=(int)h1,q=(int)h2;
int c=mix(mix(a[p*w+left],a[(p+1)*w+left],h1-p),mix(a[q*w+right],a[(q+1)*w+right],h2-q),u);
a[y*w+x]=mix(c,a[y*w+x],sat((y-edge-10)/15));}}}
var pic=bmp(a);save(pic,n+"-smooth");
if(n=="base"){var preview=new Bitmap(630,210);using(var g=Graphics.FromImage(preview)){g.Clear(Color.DarkSlateGray);g.DrawImageUnscaled(pic,-120,-210);}save(preview,"shoulder-check");save(new Bitmap(pic,375,670),"check-full");}
}}
}
