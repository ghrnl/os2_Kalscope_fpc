procedure PrepareGraphics(var RGBmap: array of byte);

var
  coords: POINTL;
  x, y  : integer;

begin

  // Give thread access to Gpi. 
  WinInitialize(0);

  // Determine mapping from logical color value to bitmap color table
  // index.  Anybody know a more direct way??? 
  DosRequestMutexSem(h_mtxLock, SEM_INDEFINITE_WAIT);
  y:=0;
  for x:=0 to nrgb-1 do
  begin
      GpiSetColor(h_psMemory, x);
      coords.x := x;
      coords.y := y;
      GpiSetPel(h_psMemory, coords)
  end;
  
  bmp2data.cbFix := 16;
  GpiQueryBitmapInfoHeader(h_bm, bmp2data);
  DosAllocMem(pointer(pbmi), sizeof(BITMAPINFO2) +
		(sizeof(RGB2) * (1 shl {<<} bmp2data.cPlanes) *
                (1 shl {<<} bmp2data.cBitCount)),
                PAG_COMMIT or PAG_READ or PAG_WRITE);
  with pbmi^ do begin
    cbFix           := bmp2data.cbFix;
    cx              := bmp2data.cx;
    cy              := bmp2data.cy;
    cPlanes         := bmp2data.cPlanes;
    cBitCount       := bmp2data.cBitCount;
    { 16 byte boundary }
    ulCompression   := bmp2data.ulCompression;
    cbImage         := bmp2data.cbImage;
    cxResolution    := bmp2data.cxResolution;
    cyResolution    := bmp2data.cyResolution;
    cclrUsed        := bmp2data.cclrUsed;
    cclrImportant   := bmp2data.cclrImportant;
    usUnits         := bmp2data.usUnits;
    usReserved      := bmp2data.usReserved;
    usRecording     := bmp2data.usRecording;
    usRendering     := bmp2data.usRendering;
    cSize1          := bmp2data.cSize1;
    cSize2          := bmp2data.cSize2;
    ulColorEncoding := bmp2data.ulColorEncoding;
    ulIdentifier    := bmp2data.ulIdentifier;
  end;
  GpiQueryBitmapBits(h_psMemory, 0, NUM_MASSES_Y-2, Bitmap[0], pbmi^);
  DosReleaseMutexSem(h_mtxLock);
  for x:=0 to nrgb-1 do
  begin
    RGBmap[x] := Bitmap[x]
  end
  
end; {PrepareGraphics}

