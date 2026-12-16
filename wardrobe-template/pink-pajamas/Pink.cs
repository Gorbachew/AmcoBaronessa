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
var a=raw(new Bitmap("../../igor-serious.png"));var d=raw(new Bitmap("../fixed-head/sleek/final/igor.png"));
string hair="M353 123|C333 240 311 255 265 329|C192 434 202 571 291 580|C254 498 263 357 368 283|C386 265 401 264 398 237|L369 147|L353 123|M526 212|C517 266 537 270 578 295|C697 358 733 482 692 544|C705 540 718 525 725 502|L727 526|L736 506|L734 551|C803 386 603 290 592 248|L548 106|L526 212";
string top="M322 317|L368 281|C361 302 351 353 356 365|C368 404 594 399 607 373|C615 358 592 310 577 293|L631 321|C642 384 656 405 666 437|C681 495 657 523 639 536|L644 601|C549 610 344 608 287 594|L291 546|C268 511 264 487 273 462|C308 400 331 396 322 317";
string shorts="M247 694|L286 680|C400 722 590 751 648 651|L665 678|C686 714 712 789 712 839|C710 853 693 865 695 905|C645 958 526 975 469 946|C403 971 252 945 198 879|L204 755|L247 694";
string shoes="M190 1600|C206 1550 294 1534 345 1565|L380 1630|L370 1675|L180 1675|L190 1600|M575 1611|C598 1555 674 1534 741 1574|L778 1675|L566 1675|L575 1611";
string cap="M330 144|L330 0|L560 0|L560 130|L543 147|C543 106 534 117 529 133|C515 78 471 50 444 65|C402 54 380 97 379 141|C370 125 365 126 365 146|L330 144";
var mh=mask(hair);var crown=mask(cap);
var temple=mask("M335 100|L355 100|C363 140 377 189 385 194|L400 236|L381 260|L330 220|L335 100|M543 100|L569 100|L579 218|L533 245|L526 213|L531 183|C540 186 543 142 543 100");
var shape=mask("M365 130|C374 126 378 146 380 147|L385 194|C375 195 377 178 370 163|L365 130|M530 132|C542 98 547 144 538 173|L530 183|L530 132");
var side=mask("M325 375|C324 407 286 406 261 431|C257 466 268 505 289 523|L345 523|L345 375|L325 375");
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
if(k==2&&y>272&&y<344&&x>300&&x<650){
bool left=x<450;double f=(344-y)/65.0;
double start=left?325-7*f:605-29*f,end=left?353+13*f:632-10*f;
double upper=left?287+(360-x)*0.25:290+(x-580)*0.34;
double u=(x-start)/(end-start);
v=Math.Min(1,Math.Max(0,Math.Min(y-upper,Math.Min(x-start+1,end-x))));
if(v>0){c=a[(345+(int)((y-344)*0.14))*w+(left?326:607)+(int)(u*25)];if(u<0.05||u>0.95)c=unchecked((int)0xffb76381);}}
if(k==2&&x>251&&x<325&&y>=380&&y<520){
if(y<435)v=0;
if(side[i]!=0){double u=Math.Max(0,Math.Min(1,(325-x)/52.0));int s=x+(int)(u*53*Math.Min(1,(520-y)/76.0));while(s<340&&((a[y*w+s]&255)<((a[y*w+s]>>8)&255)-5))s++;
c=a[y*w+s];v=((uint)side[i]>>24)/255.0;if(side[i-1]==0||side[i-w]==0&&y>381)c=unchecked((int)0xff8e5162);}}
if(k==1&&x<240&&y>881+(x-214)*1.13)v=0;
if(k==0&&y<1556)v=0;if(k==0&&y<1573&&x>595&&x<625&&y<1587-(x-595)*0.82)v=0;
l[i]=(c&0xffffff)|((int)(((uint)c>>24)*v)<<24);}
var part=bmp(l);save(part,name);using(var p=Graphics.FromImage(pic))p.DrawImageUnscaled(part,0,0);
int[] ys={1520,645,260,0};int[] heights={155,330,350,590};int[] dest={600,300,0,0};
g.DrawImage(part,new Rectangle(k==3?535:0,dest[k],550,(int)(heights[k]*0.89)),170,ys[k],620,heights[k],GraphicsUnit.Pixel);if(k==2)save(pic.Clone(new Rectangle(200,265,510,340),PixelFormat.Format32bppArgb),"top-check");k++;}
}save(sheet,"parts");save(pic,"igor");save(new Bitmap(pic,420,750),"preview");save(pic.Clone(new Rectangle(200,0,560,610),PixelFormat.Format32bppArgb),"detail");}}
