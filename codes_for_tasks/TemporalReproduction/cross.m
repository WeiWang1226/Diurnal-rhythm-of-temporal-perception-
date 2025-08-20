function crossrect=cross(crosswidth,crosslength,pxlpdeg,bkRGB,ftRGB)

widthpxl=crosswidth*pxlpdeg;
lengthpxl=crosslength*pxlpdeg;
widthpxl=2*round(widthpxl/2);
lengthpxl=2*round(lengthpxl/2)+1;

crossrect=zeros(lengthpxl,lengthpxl,3);
crossrect(:,:,1)=bkRGB(1);
crossrect(:,:,2)=bkRGB(2);
crossrect(:,:,3)=bkRGB(3);

vlinex1=round(lengthpxl/2-widthpxl/2);
vlinex2=round(lengthpxl/2+widthpxl/2);
vliney1=1;
vliney2=lengthpxl;
hlinex1=1;
hlinex2=lengthpxl;
hliney1=round(lengthpxl/2-widthpxl/2);
hliney2=round(lengthpxl/2+widthpxl/2);

crossrect(vliney1:vliney2,vlinex1:vlinex2,1)=ftRGB(1);
crossrect(vliney1:vliney2,vlinex1:vlinex2,2)=ftRGB(2);
crossrect(vliney1:vliney2,vlinex1:vlinex2,3)=ftRGB(3);

crossrect(hliney1:hliney2,hlinex1:hlinex2,1)=ftRGB(1);
crossrect(hliney1:hliney2,hlinex1:hlinex2,2)=ftRGB(2);
crossrect(hliney1:hliney2,hlinex1:hlinex2,3)=ftRGB(3);




