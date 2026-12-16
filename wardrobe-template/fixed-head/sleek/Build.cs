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
var bg=new Bitmap(w,h);using(var g=Graphics.FromImage(bg)){g.InterpolationMode=InterpolationMode.HighQualityBicubic;g.DrawImage(new Bitmap("C:/Users/Nastya/.codex/generated_images/01a27e56-9a6d-7743-942c-a1c05e884add/exec-a784facc-7c2b-4d31-bced-767fddafda6e.png"),296,0,323,326);}
var gen=raw(bg);var a=raw(new Bitmap("../base.png"));var dressed=raw(new Bitmap("../dressed.png"));var head=new int[w*h];var hair=new int[w*h];var body=(int[])a.Clone();
var m=mask("M334 0|L560 0|L560 191|L529 191|C523 241 490 274 454 273|C415 272 386 234 382 196|L334 196|L334 0");
var neck=mask("M395 198|L520 198|L520 256|L533 268|L550 277|L350 277|L391 263|L395 198");
for(int y=0;y<310;y++)for(int x=290;x<620;x++){
int i=y*w+x;double t=sat((y-295)/14.0);
if(y<270||x>315&&x<596)body[i]=mix(gen[i],a[i],t);
if(y<205)body[i]=0;
if(m[i]<0){
double f=sat((y-71)/22.0)*sat((x-381)/13.0)*sat((527-x)/13.0);
if(y>186)f*=sat((225-y)/24.0)*sat((x-392)/12.0);if(y<122)f*=Math.Max(sat((y-102)/20.0),sat((x-400)/10.0)*sat((498-x)/10.0));
int c=mix(gen[i],a[i],f);
head[i]=c;
double dx=(x-454)/80.0;double line=55+106*Math.Pow(Math.Abs(dx),3.2);
if(y<line&&y<133&&(y<123||x>=375&&x<=533)&& (y<123||((c>>16)&255)<140||x>379&&x<529)&&x>=372&&x<=536&&(uint)c>>24>0){
double r=Math.Sqrt(dx*dx+Math.Pow((y-111)/96.0,2));
int skin=mix(unchecked((int)0xffffc5a6),unchecked((int)0xffaa644f),Math.Pow(sat(r),3));
head[i]=(mix(c,skin,sat((line-y)/9))&0xffffff)|(c&unchecked((int)0xff000000));hair[i]=c;}
}
int val=hair[i]!=0?hair[i]:head[i]!=0?head[i]:body[i];
a[i]=val;
}
save(bmp(head),"head");save(bmp(hair),"ponytail");save(bmp(body),"body");save(bmp(a),"base");var result=bmp(a);foreach(var n in new[]{"02-slippers","03-shorts","03b-arm","04-top","05-hands"}){var l=raw(new Bitmap("../"+n+".png"));for(int i=0;i<l.Length;i++){if(n=="03b-arm"&&i%w<277)l[i]=0;double v=((uint)l[i]>>24)/255.0;if(v>0)a[i]=((uint)a[i]>>24)==0?l[i]:mix(a[i],l[i],v);}save(bmp(l),n);}result=bmp(a);save(result,"dressed");
var p=new Bitmap(1000,620);using(var g=Graphics.FromImage(p)){g.Clear(Color.FromArgb(245,231,236));g.InterpolationMode=InterpolationMode.HighQualityBicubic;int l=0;foreach(var pic in new[]{bmp(head),new Bitmap("base.png")}){g.DrawImage(pic,new Rectangle(l,0,500,620),329,0,250,310,GraphicsUnit.Pixel);l+=500;}}save(p,"preview");save(new Bitmap(result,375,670),"full");
}}
