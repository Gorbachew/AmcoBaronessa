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
static int blend(int a,int b,double t){int c=0;for(int k=0;k<32;k+=8)c|=(int)Math.Round(((a>>k)&255)*(1-t)+((b>>k)&255)*t)<<k;return c;}
public static void Run(){
var a=raw(new Bitmap("../fixed-head/sleek/final/igor.png"));var d=raw(new Bitmap("C:/Users/Nastya/.codex/generated_images/01a27e56-9a6d-7743-942c-a1c05e884add/exec-d4a00dcc-9ae7-4146-9080-9ecdc68c0eea.png"));
var hands=new int[w*h];var layer=new int[w*h];
for(int y=238;y<1340;y++)for(int x=0;x<w;x++){
int i=y*w+x;double side=Math.Min(1,Math.Abs(x-460)/175.0);double lift=side*Math.Max(0,1-Math.Abs(y-336)/142.0)*(x<460?18:32);double expand=Math.Max(0,1-Math.Abs(y-365)/213.0)*side*(x<460?12:-22);
if(x>229&&x<320&&y>463)expand+=Math.Max(0,1-Math.Abs(y-560)/62.0)*9;
if(x>686&&y>408&&y<543)expand-=Math.Min(9,Math.Min(y-408,543-y)*0.25);double yy=y+lift-Math.Max(0,y-850)*0.327;
double xx=x+expand;
int j=(int)yy*w+(int)xx;
int c=blend(blend(d[j],d[j+1],xx%1),blend(d[j+w],d[j+w+1],xx%1),yy%1);
double t=Math.Max(0,Math.Min(1,((int)((uint)c>>24)-35)/205.0));
int blue=(c&255)-((c>>16)&255);
if(y<287&&blue<0)t=0;
if(t>0&&yy>1090&&blue<16&&x>249&&x<670)t=Math.Max(0,Math.Min(1,(blue+30)/46.0));
if(yy>1140&&blue<0)t=0;
if(y>345&&y<680&&t<0.98&&((uint)a[i]>>24)>65&&x>85){
for(int k=1;k<=22;k++){int l=j+(x>660?-k:k);if(((uint)d[l]>>24)>240&&(d[l]&255)>((d[l]>>16)&255)+14){c=d[l];t=1;break;}}}
if(x>609&&x<656&&y>545&&y<648&&t<0.98){c=blend(d[i-36],unchecked((int)0xff494e82),0.58);t=1;}
if(x>180&&x<264&&y>463&&y<619&&((uint)a[i]>>24)>50&&t<1){
for(int k=1;k<16;k++){int l=j-k;if(((uint)d[l]>>24)>230){c=d[l];t=1;break;}}}
if(t==0&&!(x>=242&&x<328&&y>599&&y<700))continue;
if(blue<13&&((x>220&&x<380&&y>590&&y<700)||(x>686&&x<780&&y>839&&y<1005)))c=d[i+(x>680?-98:165)];
if(yy>1080&&blue<16)c=d[j-44*w];
if(y>850&&yy<1005&&x>686&&x<780&&blue<12)c=blend(d[(int)yy*w+x-87],unchecked((int)0xff586396),0.37);
if(y>851&&y<1160&&x>650&&x<832){
double v=Math.Min(1,Math.Min((y-851)/27.0,(1160-y)/80.0))*Math.Min(1,Math.Min((x-650)/43.0,(832-x)/56.0));
c=blend(c,d[(int)yy*w+939-x],v);}
if((x>230&&x<380&&y>590&&y<699)||(x>689&&x<780&&y>836&&y<1006)){
int q=d[i];int red=((q>>16)&255)-(q&255);
double opacity=Math.Min(1,Math.Max(0,(red+14)/23.0));
if(opacity>0&&((uint)q>>24)>192&&((q>>16)&255)>75)hands[i]=(q&0xffffff)|((int)Math.Round(255*opacity)<<24);}
if(x>230&&x<421&&y>568&&y<730){
double edge=234+0.0065*(y-683)*(y-683);
double mix=Math.Max(0,Math.Min(1,Math.Min(Math.Min((420-x)/42.0,(y-568)/24.0),(730-y)/35.0)));
if(x>=edge && (x>287||y>622-(x-261)*0.46)){
int offset=Math.Max(0,440-x);
int sample=i+offset-(int)(offset*0.32)*w;
c=blend(c,blend(d[sample],d[sample-w],offset*0.32%1),mix);t=Math.Max(t,mix);}
if(x<edge&&blue<14&&t>0)c=d[i-14];}
if(x>=243&&x<304&&y>=593&&y<680&&((uint)a[i]>>24)>90&&t<1){c=d[(y-33)*w+405];t=1;}
if(x>692&&x<779&&y>841&&y<880&&blue<12)c=d[(int)yy*w+939-x];
layer[i]=(c&0xffffff)|((int)Math.Round(t*255)<<24);
}
for(int y=590;y<1015;y++)for(int x=210;x<790;x++){
int i=y*w+x;if((hands[i]>>24)==-1||((uint)layer[i]>>24)<235)continue;
double sum=0;for(int u=-4;u<=4;u++)for(int v=-4;v<=4;v++)sum+=(uint)hands[i-u-2-(v+4)*w]>>24;
layer[i]=blend(layer[i],unchecked((int)0xff29204a),sum/(255*81)*0.46);}
save(bmp(hands),"hands");save(bmp(layer),"dress");var test=new Bitmap(840,750);using(var g=Graphics.FromImage(test)){g.Clear(Color.FromArgb(43,42,60));g.DrawImage(bmp(layer),0,0,420,750);g.FillRectangle(Brushes.White,420,0,420,750);g.DrawImage(bmp(layer),420,0,420,750);}save(test,"test");var result=bmp(a);using(var g=Graphics.FromImage(result)){g.DrawImageUnscaled(new Bitmap("dress.png"),0,0);g.DrawImageUnscaled(new Bitmap("hands.png"),0,0);}save(result,"igor");var check=new Bitmap(620,240);using(var g=Graphics.FromImage(check)){g.Clear(Color.DarkSlateGray);g.DrawImage(result,new Rectangle(0,0,320,240),100,485,320,240,GraphicsUnit.Pixel);g.DrawImage(result,new Rectangle(320,0,300,240),560,780,300,240,GraphicsUnit.Pixel);}save(check,"check");save(result.Clone(new Rectangle(50,230,740,780),PixelFormat.Format32bppArgb),"detail");save(new Bitmap(result,420,750),"preview");
}}
