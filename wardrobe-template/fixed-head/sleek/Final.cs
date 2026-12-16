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
var a=raw(new Bitmap("base-smooth.png"));var b=raw(new Bitmap("body-smooth.png"));var f=raw(new Bitmap("head-sleek.png"));var plain=raw(new Bitmap("head.png"));
var p=path("M370 180|L383 191|C386 219 414 271 457 271|C493 271 525 227 529 188|L545 181|L545 150|L370 150|L370 180");
var mat=new Matrix(16,0,0,16,-360*16,-180*16);p.Transform(mat);
using(var t=new Bitmap(200*16,100*16)){
using(var g=Graphics.FromImage(t)){g.FillPath(Brushes.White,p);}
for(int y=193;y<279;y++)for(int x=360;x<550;x++){
int i=y*w+x;int count=0;for(int u=0;u<16;u++)for(int v=0;v<16;v++)count+=t.GetPixel((x-360)*16+u,(y-180)*16+v).A>0?1:0;
if(x<384 && y<210 || x<386&&y>=201&&y<210){f[i]=plain[i]=b[i]=0;continue;}if(count==256&&y>=205)f[i]=a[i];if(count<256){b[i]=a[i];if(count>0 && ((uint)a[i]>>24)>240)b[i]|=unchecked((int)0xff000000);int val=count==0?0:(a[i]&0xffffff)|((int)Math.Round(count*255.0/256)<<24);f[i]=plain[i]=val;}
}}
for(int y=190;y<274;y++)for(int x=360;x<550;x++){int i=y*w+x;if(y<205||((uint)f[i+w*2]>>24)>240)b[i]=0;else b[i]=a[i];if(y<215&&x<391&&((a[i]>>16)&255)<90)f[i]=0;}
save(bmp(b).Clone(new Rectangle(280,160,340,170),PixelFormat.Format32bppArgb),"check-body");
save(bmp(f),"final/head");save(bmp(b),"final/body");f=raw(new Bitmap("final/head.png"));b=raw(new Bitmap("final/body.png"));
var merged=bmp(b);using(var gg=Graphics.FromImage(merged))gg.DrawImageUnscaled(bmp(f),0,0);save(merged,"final/igor");save(new Bitmap(merged,375,670),"check-igor");save(merged.Clone(new Rectangle(120,180,630,230),PixelFormat.Format32bppArgb),"check-neck");var preview=new Bitmap(920,560);using(var g=Graphics.FromImage(preview)){g.Clear(Color.FromArgb(36,34,32));g.InterpolationMode=InterpolationMode.HighQualityBicubic;g.DrawImage(bmp(f),new Rectangle(0,0,460,560),340,0,230,280,GraphicsUnit.Pixel);g.DrawImage(merged,new Rectangle(460,0,460,560),340,0,230,280,GraphicsUnit.Pixel);}save(preview,"check-face");
}}
