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
static double sat(double v){return Math.Max(0,Math.Min(1,v));}
static int mix(int a,int b,double t){int c=0;for(int k=0;k<32;k+=8)c|=(int)Math.Round(((a>>k)&255)*(1-t)+((b>>k)&255)*t)<<k;return c;}
public static void Run(){
var a=raw(new Bitmap("../../../igor-serious.png"));var d=raw(new Bitmap("../../fixed-head/sleek/final/igor.png"));
string hair="M353 123|C333 240 311 255 265 329|C192 434 202 571 291 580|C254 498 263 357 368 283|C386 265 401 264 398 237|L369 147|L353 123|M526 212|C517 266 537 270 578 295|C697 358 733 482 692 544|C705 540 718 525 725 502|L727 526|L736 506|L734 551|C803 386 603 290 592 248|L548 106|L526 212";
string top="M322 317|L368 281|C361 302 351 353 356 365|C368 404 594 399 607 373|C615 358 592 310 577 293|L631 321|C642 384 656 405 666 437|C681 495 657 523 639 536|L644 601|C549 610 344 608 287 594|L291 546|C268 511 264 487 273 462|C308 400 331 396 322 317";
string shorts="M247 694|L286 680|C400 722 590 751 648 651|L665 678|C686 714 712 789 712 839|C710 853 693 865 695 905|C645 958 526 975 469 946|C403 971 252 945 198 879|L204 755|L247 694";
string shoes="M190 1600|C206 1550 294 1534 345 1565|L380 1630|L370 1675|L180 1675|L190 1600|M575 1611|C598 1555 674 1534 741 1574|L778 1675|L566 1675|L575 1611";
string cap="M330 144|L330 0|L560 0|L560 130|L543 147|C543 106 534 117 529 133|C515 78 471 50 444 65|C402 54 380 97 379 141|C370 125 365 126 365 146|L330 144";
var mh=mask(hair);var crown=mask(cap);
var temple=mask("M335 100|L355 100|C363 140 377 189 385 194|L400 236|L381 260|L330 220|L335 100|M543 100|L569 100|L579 218|L533 245|L526 213|L531 183|C540 186 543 142 543 100");
var shape=mask("M365 130|C374 126 378 146 380 147|L385 194|C375 195 377 178 370 163|L365 130|M530 132|C542 98 547 144 538 173|L530 183|L530 132");
for(int j=0;j<w*h;j++){int x=j%w,y=j/w;
if(y<150&&x>350&&x<550)mh[j]=crown[j];
if(y>108&&y<230&&((x<370)||(x>541)))mh[j]=unchecked((int)0xffffffff);
if(temple[j]<0&&y>147&&mh[j]>=0)mh[j]=temple[j];
if(shape[j]<0)mh[j]=0;
}
var mt=mask(top);var ms=mask(shorts);var mf=mask(shoes);
var pic=bmp(d);var sheet=new Bitmap(1100,760);
using(var g=Graphics.FromImage(sheet)){g.Clear(Color.FromArgb(53,50,62));
int k=0;
foreach(var name in new[]{"slippers","shorts","top","hair"}){
var m=new[]{mf,ms,mt,mh}[k];var l=new int[w*h];
for(int i=0;i<l.Length;i++){
int x=i%w,y=i/w,c=a[i],r=(c>>16)&255,gr=(c>>8)&255,b=c&255;double v=((uint)m[i]>>24)/255.0;
if(k<3)v*=Math.Max(0,Math.Min(1,(b-gr+12)/14.0));
if(k==2&&y>=275&&y<=344&&x>300&&x<650){
bool left=x<450;double f=(344-y)/65.0;
double start=left?325-4*f+2*f*f:606-21*f-9*f*f,end=left?353+5*f+6*f*f:632-17*f;
double upper=left?281+(362-x)*0.27:282+(x-579)*0.317;
double u=(x-start)/(end-start);
v=sat(Math.Min(y-upper+0.5,Math.Min(x-start+0.5,end-x+0.5)));
if(v>0){double s=(left?326:607)+u*(left?26:24);
int q=345*w+(int)s;c=mix(a[q],a[q+1],s%1);
double edge=Math.Min(x-start,end-x);
c=mix(c,unchecked((int)0xffffcee0),0.38*Math.Exp(-Math.Pow(edge-3,2)/1.8));
c=mix(c,unchecked((int)0xff9a4f6b),sat(1.35-edge)*0.85);}}
if(k==2&&x>251&&x<378&&y>=375&&y<520){
double t=(y-375)/56.0;
double left=y<431?325-64*t*t*(2.45-1.45*t):261-1.5*Math.Sin((y-431)/15.0)+Math.Pow((y-431)/89.0,3)*20;
if(y<431&&x<325||y>=431&&x<303)v=sat(x-left+0.5);
if(v>0&&x<355){
double start= y<400?325-10*Math.Pow((y-375)/25.0,1.6):y<470?315-0.56*(y-400):276-0.28*(y-470)+0.008*(y-470)*(y-470);
double s=x+Math.Max(0,start-left)*sat((355-x)/(355-left));
int q=y*w+(int)s;c=mix(a[q],a[q+1],s%1);
c=mix(c,unchecked((int)0xff88435d),sat(1.4-(x-left))*0.85);}}
if(k==2&&y<315)v*=sat(((uint)d[i]>>24)/245.0);
if(k==1&&x<240&&y>881+(x-214)*1.13)v=0;
if(k==0&&y<1590){
double dx=x<450?x-285:x-668;
double edge=(x<450?1556:1561)+0.0048*dx*dx+0.72*Math.Sin(x*1.6)+0.64*Math.Cos(x*0.49)+0.6*Math.Sin(x*2.83);
v=sat(y-edge+0.5);
if(v>0&&b<gr+1)c=a[(y+7)*w+x];}
if(k==3&&x>=357&&x<=552&&y>=105&&y<280){
int ba=(int)((uint)d[i]>>24);
if(y<190&&ba<249&&((uint)a[i]>>24)>175){
v=1;if(shape[i]<0||r-gr>52&&gr-b<49)c=a[i+(x<450?-9:9)];}
if(y>=190&&y<270&&x>372&&x<536){
int dir=x<450?-1:1;
double edge=x<450?384+12*Math.Sin((y-188)/80.0*1.93):528-7*Math.Sin((y-189)/80.0*2.35);
double dist=x<450?edge-x:x-edge;
v=sat(dist+0.5-Math.Max(0,y-254)*0.82);
if(dist<12&&v>0)c=a[i+dir*(int)Math.Round(6*sat((12-dist)/12))];
}
if(ba<246&&((uint)a[i]>>24)>210){
v=1;if(((uint)c>>24)<235)c=a[i];
if(y>190&&y<270&&x>380&&x<535&&r-gr>48)c=a[i+(x<450?-7:7)];
}
}
int alpha=(int)(((uint)c>>24)*v);l[i]=alpha<4?0:(c&0xffffff)|(alpha<<24);}
var part=bmp(l);save(part,name);using(var p=Graphics.FromImage(pic))p.DrawImageUnscaled(part,0,0);
int[] ys={1520,645,260,0};int[] heights={155,330,350,590};int[] dest={600,300,0,0};
g.DrawImage(part,new Rectangle(k==3?535:0,dest[k],550,(int)(heights[k]*0.89)),170,ys[k],620,heights[k],GraphicsUnit.Pixel);if(k==2)save(pic.Clone(new Rectangle(200,265,510,340),PixelFormat.Format32bppArgb),"top-check");k++;}
}save(sheet,"parts");save(pic,"igor");save(new Bitmap(pic,420,750),"preview");save(pic.Clone(new Rectangle(200,0,560,610),PixelFormat.Format32bppArgb),"detail");}}
