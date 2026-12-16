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
var a=raw(new Bitmap("../igor-serious.png"));var d=raw(new Bitmap("draft.png"));
string hands="M249 626|C273 617 304 597 320 599|C330 601 364 609 363 616|C362 625 348 623 322 619|C347 630 380 649 373 657|C368 663 355 655 342 652|C360 661 369 665 365 672|C360 681 333 668 313 664|C329 674 349 679 344 688|C338 696 309 682 288 683|C270 686 249 710 207 687|L225 647|L249 626|M711 832|C715 849 691 858 695 907|L687 970|L705 1020|L790 990|L788 830|L711 832";
string hair="M353 123|C333 240 311 255 265 329|C192 434 202 571 291 580|C254 498 263 357 368 283|C386 265 401 264 398 237|L369 147|L353 123|M526 212|C517 266 537 270 578 295|C697 358 733 482 692 544|L731 525|L734 551|C803 386 603 290 592 248|L548 106|L526 212";
string top="M322 317|L368 281|C361 302 351 353 356 365|C368 404 594 399 607 373|C615 358 592 310 577 293|L631 321|C642 384 656 405 666 437|C681 495 657 523 639 536|L644 601|C549 610 344 608 287 594|L291 546|C268 511 264 487 273 462|C308 400 331 396 322 317";
string shorts="M247 694|L286 680|C400 722 590 751 648 651|L665 678|C686 714 712 789 712 839|C710 853 693 865 695 905|C645 958 526 975 469 946|C403 971 252 945 198 879|L204 755|L247 694";
string shoes="M190 1600|C206 1550 294 1534 345 1565|L380 1630|L370 1675|L180 1675|L190 1600|M575 1611|C598 1555 674 1534 741 1574|L778 1675|L566 1675|L575 1611";
var hand=mask(hands);
for(int i=0;i<a.Length;i++){
int y=i/w,x=i%w;
double f=Math.Max(0,Math.Min(1,Math.Max(Math.Min((y-112)/24.0,Math.Max((398-x)/24.0,(x-513)/23.0)),(y-278)/20.0)));
if(y>957)f=Math.Max(0,Math.Min(1,(990-y)/32.0));
if(y>1490)f=Math.Min(1,(y-1490)/40.0);
if(y>580&&y<651&&x>273&&x<625)f=Math.Min(f,Math.Max(0,(625-y)/16.0));
if(y>=651&&y<678&&x>285&&x<610)f=Math.Min(f,(y-651)/27.0);
if(y>290&&y<712&&x<220)f*=Math.Max(0,(x-180)/40.0);
if(x>719&&y>774&&y<980)f*=Math.Max(0,(830-y)/56.0);
if(hand[i]!=0 && (x<400||x>719||y>872))f=0;
if(f<=0)d[i]=a[i];else if(f<1){int c=0;for(int k=0;k<32;k+=8)c|=(int)Math.Round(((a[i]>>k)&255)*(1-f)+((d[i]>>k)&255)*f)<<k;d[i]=c;}
}
for(int y=45;y<278;y++)for(int x=367;x<542;x++)d[y*w+x]=a[y*w+x];
var b=bmp(d);save(b,"01-base");
layer(b,"02-slippers",shoes,a);layer(b,"03-shorts",shorts,a);layer(b,"03b-arm","M262 419|C282 417 300 396 324 372|C327 402 287 437 275 479|L257 456|L262 419",a);
layer(b,"04-top",top,a);layer(b,"05-hands",hands,a);layer(b,"06-locks",hair,a);save(b,"assembled");
var r=raw(b);int diff=0;for(int y=45;y<278;y++)for(int x=367;x<542;x++)if(r[y*w+x]!=a[y*w+x])diff++;Console.WriteLine(diff);
var check=new Bitmap(940,810);using(var g=Graphics.FromImage(check)){g.Clear(Color.LightGray);g.FillRectangle(Brushes.DarkSlateGray,470,0,470,810);g.DrawImage(bmp(d),0,0,452,807);g.DrawImage(b,470,0,452,807);}save(check,"check");
save(b.Clone(new Rectangle(184,250,595,730),PixelFormat.Format32bppArgb),"detail");
save(b.Clone(new Rectangle(350,36,204,245),PixelFormat.Format32bppArgb),"face");
var guide=new Bitmap(w,h);using(var g=Graphics.FromImage(guide)){g.SmoothingMode=SmoothingMode.AntiAlias;foreach(var s in new[]{hands,hair,top,shorts,shoes})g.DrawPath(new Pen(Color.Turquoise,2),path(s));foreach(int y in new[]{290,473,600,720,900,1555})g.DrawLine(new Pen(Color.Magenta,1),170,y,759,y);}save(guide,"07-guide");
}}
