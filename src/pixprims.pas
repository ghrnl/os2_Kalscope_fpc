
const
  xclip = NUM_MASSES_X div 1; // 600; // max value is NUM_MASSES_X
  yclip = NUM_MASSES_Y div 1; // 300; // max value is NUM_MASSES_Y
  
  kmax = nrgb-2; // <= nrgb-1
  kmin     =  1; // >= 1
  
procedure PutPixel(x,y,k: integer);
begin
  node[x,y]:=k
end; {PutPixel}

procedure SetPixel; // (x,y,k: integer);
begin
  PutPixel (             x,             y,k); { upper left corner  }
  PutPixel (NUM_MASSES_X-x,             y,k); { upper right corner }
  PutPixel (             x,NUM_MASSES_Y-y,k); { lower left corner  }
  Putpixel (NUM_MASSES_X-x,NUM_MASSES_Y-y,k); { lower right corner }
end; {SetPixel}

procedure BlankPixel; // (x,y,k: integer);
begin
  PutPixel (             x,             y,0); { upper left corner  }
  PutPixel (NUM_MASSES_X-x,             y,0); { upper right corner }
  PutPixel (             x,NUM_MASSES_Y-y,0); { lower left corner  }
  Putpixel (NUM_MASSES_X-x,NUM_MASSES_Y-y,0); { lower right corner }
end; {BlankPixel}

procedure GetPixelP(x,y: integer; var k: integer);
begin
  k := node[x,y]
end; {GetPixelP}

function GetPixel(x,y: integer): integer; // ; var k: integer);
begin
  GetPixel := node[x,y]
end; {GetPixel}

procedure TurnX;
begin
  k:=k+dk;            { next color }
  if k>kmax then k:=kmin;
                      { color 9 - 14 do not use 15 }
  dx:=-dx;	      { x step = -x step }
  x:=x+dx;            { x = x + x step }
  x:=x+dx;            { again for slide }
end; {TurnX}

procedure TurnY;
begin
  k:=k+dk;            { next color }
  if k>kmax then k:=kmin;
                      { color 9 - 14 do not use 15 }
  dy:=-dy;            { y step = -y step }
  y:=y+dy;            { y = y + y step }
end; {TurnY}

procedure init_model;
begin
   x := 0;
   y := 0;
   dx:= 1;
   dy:= 1;
   dk:= 1;
   k := kmin;
   if (kmin<1) then begin
     writeln('Fatal: kmin (',kmin,') too small');
     halt;
   end;
   if (kmax>nrgb-1) then begin
     writeln('Fatal: kmax (',kmax,') too large');
     halt;
   end;
end; {init_model}

