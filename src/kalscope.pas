program kalscope;

// kalscope modelled after FastGPI, SQUOTVHI.
// G.H. Renkema 2026
// SQUOTVHI:  Originally a Z80 Machine Language Program.
// Converted to Turbo Pascal by Eric F. Tchong. Sept 14, 1993
// Ref.: 80 Micro, June 1954 - pages 83 to 92.
// Version 6.0 - July 3, 1997 Eric F. Tchong - Aruba

{$APPTYPE GUI}

uses os2def, pmwin, pmgpi, pmbitmap, pmdev, doscalls, sysutils;

{$i pmgpi.inc}

const
  // Standard menu commands handled by default msg handler
  ID_NEWTEXT  = 1001;

const
  MULT=2; // default 2, max 4, dep on screensize and taste
  NUM_MASSES_X = MULT*320;
  NUM_MASSES_Y = MULT*240; // product is larger than MAXINT
  
  npal =   16; // entries in palette
  nrgb = npal; // entries in RGBmap, typ. equal to npal (!)

const
  TP16Palette: array[0..npal-1] of longint =
      ($000000,$A80000,$0054A8,$A8A800,$545454,$00A800,$FC8484,$FCFC54,
       $A8A8A8,$54FC54,$FC54FC,$5454FC,$A800A8,$0000A8,$FCFCFC,$54FCFC);

type
  HDC  = cardinal; // ! longword
  TID  = cardinal; // ! longword
  HMTX = longint;  // ! longint, not HMTX=longword
  Array2D = array of array of integer;

var
  h_ab      : HAB;
  h_wndFrame, h_wndClient: HWND;
  h_dc, h_dcMemory       : HDC;
  h_ps, h_psMemory       : HPS;
  h_mtxLock: HMTX;
  tidModel : TID;
  ModelSuspended: boolean = FALSE;
  h_bm     : HBITMAP;
  bmih     : BITMAPINFOHEADER2;
  bmp2data : BITMAPINFOHEADER2;
  pbmi     : PBITMAPINFO2;
  
  RGBmap: array [0..nrgb-1] of byte;
  Bitmap: array [0..NUM_MASSES_X*NUM_MASSES_Y-1] of byte;
  aptl  : array [0..3-1] of POINTL = ((x:0;y:0),(x:NUM_MASSES_X;y:NUM_MASSES_Y),(x:0;y:0));
  node  : Array2D;
  
  t_ms_start, t_ms_elapsed: cardinal;
  
{$i Model.pas}
{$i shortfrommp.pas}
{$i window_func.pas}

var
  h_mq   : HMQ;
  q_msg  : QMSG;
  flFlags: ULONG;
  szClass: pChar = 'MyClass';

begin

  flFlags := FCF_TITLEBAR or
             FCF_MINBUTTON or
             FCF_TASKLIST or
             FCF_SYSMENU;

  h_ab := WinInitialize(0);
  if (h_ab = 0) then
  begin
    writeln('Error doing WinInitialize()');
    halt(1);
  end;
  
  h_mq := WinCreateMsgQueue(h_ab, 0);
  if ( h_mq = 0 ) then
  begin
    writeln('Error doing WinCreateMsgQueue()');
    halt(2);
  end;
  
  if not(WinRegisterClass(h_ab,  szClass, @window_func,
                        CS_SIZEREDRAW, 0)) then
  begin
    writeln('Error doing WinRegisterClass()');
    halt(3);
  end;
  
  h_wndFrame := WinCreateStdWindow(HWND_DESKTOP, WS_VISIBLE, @flFlags,
                                  szClass, 'Kaleidoscope/SQUOTVHI',
                                  WS_VISIBLE, 0, 0, @h_wndClient);
  if (h_wndFrame = 0) then
  begin
    writeln('Error doing WinCreateStdWindow()');
    halt(4);
  end;
  
  WinSetWindowPos(h_wndFrame,
                  0,
                  60,
                  WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - (NUM_MASSES_Y+60),
                  NUM_MASSES_X,
		  NUM_MASSES_Y + WinQuerySysValue(HWND_DESKTOP,
			SV_CYTITLEBAR) - 2, SWP_SIZE or SWP_MOVE);
  
  while WinGetMsg(h_ab, q_msg, 0, 0, 0) do
    WinDispatchMsg(h_ab, q_msg);
  
  WinDestroyWindow(h_wndFrame);
  WinDestroyMsgQueue(h_mq);
  WinTerminate(h_ab);
  
  halt(0);

end.

