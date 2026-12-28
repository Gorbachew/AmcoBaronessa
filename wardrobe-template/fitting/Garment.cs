using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using System.IO;

// Bake a piecewise garment mesh into Igor's coordinate system.
// Source coordinates are percentages of the visible card, destination in pixels.
public class Garment {
    const int W=939,H=1675;
    int[] src, dst=new int[W*H];
    int w,h,l,t,r,b;
    string name;
    public Garment(string id) {
        name=id;
        using(var a=new Bitmap("game/wardrobe/icons/"+id+".png")){
            w=a.Width; h=a.Height; l=w;t=h;
            src=new int[w*h];
            var data=a.LockBits(new Rectangle(0,0,w,h),ImageLockMode.ReadOnly,PixelFormat.Format32bppArgb);
            Marshal.Copy(data.Scan0,src,0,src.Length);
            a.UnlockBits(data);
            for(int y=0;y<h;y++)for(int x=0;x<w;x++)if((src[y*w+x]>>24)!=0){
                l=Math.Min(l,x);r=Math.Max(r,x+1);t=Math.Min(t,y);b=Math.Max(b,y+1);
            }
        }
    }
    void Sample(int x,int y,double u,double v) {
        if(x<0||x>=W||y<0||y>=H)return;
        double a=l+(r-l)*u/100-.5,c=t+(b-t)*v/100-.5;
        int i=(int)Math.Floor(a),j=(int)Math.Floor(c);
        if(i<0||j<0||i>=w-1||j>=h-1)return;
        a-=i;c-=j;
        double alpha=0,red=0,green=0,blue=0;
        for(int k=0;k<4;k++){
            uint p=(uint)src[(j+k/2)*w+i+k%2];
            double wt=(p>>24)*(k<2?1-c:c)*(k%2==0?1-a:a);
            alpha+=wt;red+=wt*((p>>16)&255);green+=wt*((p>>8)&255);blue+=wt*(p&255);
        }
        if(alpha<1||alpha+1<(uint)dst[y*W+x]>>24)return;
        dst[y*W+x]=((int)(alpha+.5)<<24)|((int)(red/alpha+.5)<<16)|((int)(green/alpha+.5)<<8)|(int)(blue/alpha+.5);
    }
    // Each row: source y, model y, source left/right, model left/right.
    public void Rows(double[] rows) {
        for(int n=0;n+11<rows.Length;n+=6){
            var q=new double[6];
            for(int y=(int)rows[n+1];y<rows[n+7];y++){
                double f=(y-rows[n+1])/(rows[n+7]-rows[n+1]);
                for(int k=0;k<6;k++)q[k]=rows[n+k]*(1-f)+rows[n+k+6]*f;
                for(int x=(int)q[4];x<q[5];x++)Sample(x,y,q[2]+(x-q[4])*(q[3]-q[2])/(q[5]-q[4]),q[0]);
            }
        }
    }
    // Map the sleeve along shoulder, elbow and wrist with a miter at the bend.
    public void Sleeve(bool left,double[] points) {
        for(int n=0;n+11<points.Length;n+=6){
            for(double f=0;f<1;f+=.001){
                double v=points[n]*(1-f)+points[n+6]*f;
                double u=points[n+1]*(1-f)+points[n+7]*f;
                double sw=points[n+2]*(1-f)+points[n+8]*f;
                double x=points[n+3]*(1-f)+points[n+9]*f;
                double y=points[n+4]*(1-f)+points[n+10]*f;
                double radius=points[n+5]*(1-f)+points[n+11]*f;
                double angle=left?Math.Max(-.76,Math.Min(.76,(y-505)*.011)):-.12;
                for(double d=-radius;d<radius;d+=.48)
                    Sample((int)(x+d*Math.Cos(angle)),(int)(y-d*Math.Sin(angle)),u+d*sw/radius,v);
            }
        }
    }
    public void Save(){
        using(var a=new Bitmap(W,H,PixelFormat.Format32bppArgb)){
            var data=a.LockBits(new Rectangle(0,0,W,H),ImageLockMode.WriteOnly,PixelFormat.Format32bppArgb);
            Marshal.Copy(dst,0,data.Scan0,dst.Length);a.UnlockBits(data);
            a.Save("game/wardrobe/clothing/"+name+".png",ImageFormat.Png);
        }
    }
}
