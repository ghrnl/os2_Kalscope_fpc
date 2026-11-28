// function Model(param: pointer): cardinal; cdecl;
procedure Model(param: pointer); cdecl;

{$i DisplayPlane.pas}
{$i PrepareGraphics.pas}

var
  count  : longint;		// counter
  x,y    : integer;		// Temporary variables and flags
  achFrameRate: array[0..48-1] of char;

var
  k          : integer;
  dx, dy, dk : integer;
  primcnt    : integer;
  maxprimcnt : integer;

{$i pixprims.pas}
  
begin

  // C does this by default
  fillchar(achFrameRate,sizeof(achFrameRate),0);

  // Work out mapping from bitmap color table to our logical palette.
  PrepareGraphics(RGBmap);

  // Allocate node storage from the heap.
  setlength(Node,NUM_MASSES_X,NUM_MASSES_Y);

  // Start at time 0.
  count := 0;
  
  // init the model
  init_model;
  maxprimcnt := 1*(NUM_MASSES_X + NUM_MASSES_Y) div 1;

  // Main simulation loop.
  while true do
  begin
    while ModelSuspended do
      DosSleep(100);

    for primcnt:=0 to maxprimcnt do begin
      
      x := x+dx;               { x = x + x step }
      if x>xclip-1 then TurnX; { Is x > x-limit then bounce }
      if x<1       then TurnX; { Is x = 0 then bounce }
      
      y := y+dy;               { y = y + y step }
      if y>yclip-1 then TurnY; { Is y > y-limit then bounce }
      if y<1       then TurnY; { Is y = 0 then bounce }
      
      { test point x,y  reset point if set }
      if GetPixel(x,y)=0 then SetPixel else BlankPixel;

    end; {for primcnt}
    
    // Display results.
    DisplayPlane;
    
    // Advance counter.
    count := count+1;
    
    // update timer
    t_ms_elapsed := GetTickCount64-t_ms_start;
    
    // try to calc actual Fps about every (couple of) seconds...
    if (count = 512)  then begin
      achFrameRate := Format( 'Kaleidoscope %d Fps', [(count*1000) div t_ms_elapsed ] );
      // WinPostMsg (cardinal(param), WM_COMMAND, pointer(ID_NEWTEXT), @achFrameRate );
      WinPostMsg (h_wndFrame     , WM_COMMAND, pointer(ID_NEWTEXT), @achFrameRate );
      // some resets
      t_ms_start := GetTickCount64;
      count := 0;
    end;
    
  end; {while}
  
  DosSleep (1);
  // Model:=0;
  
end; {Model}

