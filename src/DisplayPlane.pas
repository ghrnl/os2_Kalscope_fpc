procedure DisplayPlane;

{$DEFINE STRICT}

{$IFDEF STRICT}
const
  min_disp_val =      0; // hard coded
  max_disp_val = nrgb-1; // hard coded

var
  disp_val: integer;
{$ENDIF}

var
  x, y    : integer;

begin

  for y := 0 to 1*NUM_MASSES_Y-1 do begin
    for x := 0 TO 1*NUM_MASSES_X-1 do begin
      {$IFDEF STRICT}
      disp_val:=node[x,y];
      if (disp_val > max_disp_val) then
        disp_val := max_disp_val;
      if (disp_val < min_disp_val) then
        disp_val := min_disp_val;
      Bitmap[y*NUM_MASSES_X+x] := RGBmap[disp_val];
      {$ELSE}
      Bitmap[y*NUM_MASSES_X+x] := RGBmap[node[x,y]];
      {$ENDIF}
    end; {for x}
  end; {for y}
  
  DosRequestMutexSem(h_mtxLock, SEM_INDEFINITE_WAIT);

  {  This is the key to the speed. Instead of doing a GPI call to set the
     color and a GPI call to set the pixel for EACH pixel, we get by
     with only two GPI calls. }
  GpiSetBitmapBits(h_psMemory, 0, NUM_MASSES_Y-2, Bitmap[0], pbmi^);
  GpiBitBlt(h_ps, h_psMemory, 3, aptl[0], ROP_SRCCOPY, BBO_AND);

  DosReleaseMutexSem(h_mtxLock);
  
end; {DisplayPlane}

