# yolo_triplet_sheet_fix.py
import os,sys,glob,math,cv2,numpy as np
from ultralytics import YOLO
if len(sys.argv)<4:print("usage: python yolo_triplet_sheet_fix.py <input_dir> <output_dir> <model_path>");sys.exit(1)
inp,out,mdl=sys.argv[1],sys.argv[2],sys.argv[3];os.makedirs(out,exist_ok=True)
def list_images(d):
    ex=("*.[Jj][Pp][Gg]","*.[Jj][Pp][Ee][Gg]","*.[Pp][Nn][Gg]","*.[Jj][Ff][Ii][Ff]","*.[Ww][Ee][Bb][Pp]")
    r=[];[r.extend(glob.glob(os.path.join(d,"**",e),recursive=True)) for e in ex];return sorted(set(r))
def resize_h(im,h):
    h0,w0=im.shape[:2]
    if h0==0 or w0==0:return im
    w=int(round(w0*h/float(h0)));return cv2.resize(im,(max(1,w),h))
def mosaic(crops,tile=192,cols=4):
    if len(crops)==0:return None
    rows=int(math.ceil(len(crops)/cols));w,h=cols*tile,rows*tile;canv=np.full((h,w,3),255,np.uint8)
    for i,c in enumerate(crops):
        if c is None or c.size==0:continue
        ch,cw=c.shape[:2]
        if ch==0 or cw==0:continue
        s=min(tile/float(cw),tile/float(ch),1.0);nw,nh=max(1,int(round(cw*s))),max(1,int(round(ch*s)))
        c=cv2.resize(c,(nw,nh));r,cx=divmod(i,cols);y=r*tile+(tile-nh)//2;x=cx*tile+(tile-nw)//2
        y=max(0,min(y,h-nh));x=max(0,min(x,w-nw));canv[y:y+nh,x:x+nw]=c
    return canv
def draw_boxes(img,res,names):
    boxed=img.copy();crops=[]
    for b in res.boxes:
        x1,y1,x2,y2=b.xyxy[0].int().tolist()
        x1=max(0,x1);y1=max(0,y1);x2=min(img.shape[1],x2);y2=min(img.shape[0],y2)
        if x2<=x1 or y2<=y1:continue
        cls=int(b.cls[0]);conf=float(b.conf[0]);cv2.rectangle(boxed,(x1,y1),(x2,y2),(0,255,0),2)
        lbl=(names.get(cls,cls) if hasattr(names,"get") else str(cls))+f" {conf:.2f}"
        t=cv2.getTextSize(lbl,cv2.FONT_HERSHEY_SIMPLEX,0.6,2)[0];ty=max(0,y1-6)
        cv2.rectangle(boxed,(x1,ty-t[1]-6),(x1+t[0]+6,ty),(0,255,0),-1)
        cv2.putText(boxed,lbl,(x1+3,ty-3),cv2.FONT_HERSHEY_SIMPLEX,0.6,(0,0,0),2,cv2.LINE_AA)
        crops.append(img[y1:y2,x1:x2].copy())
    return boxed,crops
def pad_to_width(im,w,color=255):
    h,ww=im.shape[:2]
    if ww==w:return im
    canv=np.full((h,w,3),color,np.uint8);canv[:,0:ww]=im;return canv
paths=list_images(inp);model=YOLO(mdl);H=640;SEP=8;MAX_H=12000
triplets=[]
for p in paths:
    img=cv2.imread(p)
    if img is None or img.size==0:continue
    r=model.predict(img,verbose=False)[0]
    boxed,crops=draw_boxes(img,r,model.names)
    if len(crops)==0:print("skip(no_crops):",p);continue
    mos=mosaic(crops,192,4)
    trip=cv2.hconcat([resize_h(img,H),resize_h(boxed,H),resize_h(mos,H)])
    triplets.append(trip);print("ok:",p)
if len(triplets)==0:print("no_detections");sys.exit(0)
per_page=max(1,(MAX_H+SEP)//(H+SEP))
pages=[triplets[i:i+per_page] for i in range(0,len(triplets),per_page)]
for idx,pg in enumerate(pages,1):
    W=max(im.shape[1] for im in pg)
    sep=np.full((SEP,W,3),255,np.uint8)
    sheet=[pad_to_width(pg[0],W)]
    for im in pg[1:]:
        sheet.append(sep);sheet.append(pad_to_width(im,W))
    out_img=cv2.vconcat(sheet)
    out_path=os.path.join(out,f"triplets_sheet_{idx}.jpg")
    cv2.imwrite(out_path,out_img);print("saved:",out_path)
print("done:",out)
