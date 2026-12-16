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
public static void Run(){
var a=raw(new Bitmap("../01-base.png"));var b=raw(new Bitmap("../assembled.png"));
var m=mask("M366 133|C370 126 375 132 379 142|C380 99 396 53 445 65|C469 51 515 76 529 133|C535 110 545 113 542 146|C540 172 540 183 529 182|C525 211 520 227 504 243|C473 289 419 279 397 237|C391 224 386 211 385 193|C372 194 376 168 366 148|L366 133");
var hair=mask("M200 0|L650 0|L650 291|L573 284|C550 276 533 267 527 262|L520 216|L396 214|C405 265 394 261 349 279|L200 288|L200 0");
var body=new int[a.Length];var head=new int[a.Length];var locks=new int[a.Length];var orig=new int[a.Length];
for(int i=0;i<a.Length;i++){
int x=i%w,y=i/w;
if(m[i]>=0){if(hair[i]<0)locks[i]=a[i];else body[i]=a[i];continue;}
orig[i]=head[i]=a[i];
if(x<384||x>526||y<66||y>265|| (y>=110&&y<=154&& (x<440||x>464)) || (y>=165&&y<=189&&x>=430&&x<=474) ||(y>=190&&y<=225&&x>=424&&x<=488))continue;
double[] sums=new double[3];double total=0;int col=a[i]&unchecked((int)0xff000000);
for(int v=-4;v<=4;v++)for(int u=-4;u<=4;u++){
int j=i+w*v+u;if(m[j]>=0)continue;double delta=0;
for(int k=0;k<3;k++){int q=((a[i]>>(8*k))&255)-((a[j]>>(8*k))&255);delta+=q*q;}
double weight=Math.Exp(-(u*u+v*v)/5.5-delta/540);
for(int k=0;k<3;k++)sums[k]+=weight*((a[j]>>(8*k))&255);
total+=weight;}
for(int k=0;k<3;k++)col|=(int)Math.Round(sums[k]/total)<<(8*k);
head[i]=a[i]=b[i]=col;
}
save(bmp(head),"head");save(bmp(orig),"original");save(bmp(body),"body");save(bmp(locks),"hair");save(bmp(a),"base");save(bmp(b),"dressed");
var preview=new Bitmap(960,570);using(var g=Graphics.FromImage(preview)){g.Clear(Color.FromArgb(240,226,228));g.InterpolationMode=InterpolationMode.HighQualityBicubic;int l=0;foreach(var pic in new[]{new Bitmap("../01-base.png"),bmp(a)}){g.DrawImage(pic,new Rectangle(l,0,480,570),335,0,240,285,GraphicsUnit.Pixel);l+=480;}}save(preview,"compare");
var t=raw(new Bitmap("body.png"));var f=raw(new Bitmap("head.png"));var z=raw(new Bitmap("hair.png"));int err=0;for(int i=0;i<a.Length;i++)if((t[i]|f[i]|z[i])!=a[i])err++;Console.WriteLine(err);
}}
