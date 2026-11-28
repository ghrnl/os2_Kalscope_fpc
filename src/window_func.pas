function window_func(handle, mess: ULONG; parm1,parm2: pointer): pointer; cdecl; export;

var
  sizl: SIZEL;
  { extra }
  xxx1: DevOpenStruc;

begin
  case mess of
  
  WM_CREATE: begin
      // Create presentation space for screen.
      h_dc := WinOpenWindowDC(handle);
      sizl.cx := 0;
      sizl.cy := 0;
      h_ps := GpiCreatePS(h_ab, h_dc, sizl,
		PU_PELS or GPIT_MICRO or GPIA_ASSOC or GPIF_DEFAULT);

      // Create presentation space for memory image of screen.
      fillchar(xxx1,sizeof(xxx1),0);
      h_dcMemory := DevOpenDC(h_ab, OD_MEMORY, '*', 0, xxx1 {0}, 0);
      sizl.cx := 0;
      sizl.cy := 0;
      h_psMemory := GpiCreatePS(h_ab, h_dcMemory, sizl,
		PU_PELS or GPIT_MICRO or GPIA_ASSOC or GPIF_DEFAULT);

      // Create bitmap for memory image of screen.
      fillchar(bmih,sizeof(bmih),0); // swap args 2 & 3 wrt C
      bmih.cbFix := sizeof(bmih);
      bmih.cx := NUM_MASSES_X;
      bmih.cy := NUM_MASSES_Y;
      bmih.cPlanes := 1;
      bmih.cBitCount := 8;
      h_bm := GpiCreateBitmap(h_psMemory, bmih, 0, nil, nil);
      GpiSetBitmap(h_psMemory, h_bm);

      // Set up palette for screen image.
      // palette ==  TP16Palette // highest byte zero
      GpiCreateLogColorTable(h_psMemory, LCOL_PURECOLOR,
		LCOLF_CONSECRGB, 0, npal, TP16Palette[0]);
      GpiSetBackMix(h_psMemory, BM_OVERPAINT);

      // Create a semaphore to control access to the memory image
      // presentation space. Only one thread can perform Gpi operations
      // on it at a time.
      DosCreateMutexSem('\SEM32\Lock', h_mtxLock, 0, 0);

      // Create a thread to run the system model.
      DosCreateThread(tidModel, @Model, pointer(h_wndFrame), 0, 4096);
      
      // Take the input focus.
      WinFocusChange(HWND_DESKTOP, handle, 0);
      
      // init timer
      t_ms_start := GetTickCount64;
      end;

  WM_COMMAND: begin
      case ( SHORT1FROMMP ( parm1 ) ) of
           ID_NEWTEXT: begin
           // Write new text string to the title bar
             
           WinSetWindowText ( h_wndFrame, {(PSZ)} PChar(parm2) );
           end;
          end; {case}
      end; {WM_COMMAND}

  WM_ERASEBACKGROUND,
  WM_PAINT: begin
      // Copy the memory image of the screen out to the real screen.
      DosRequestMutexSem(h_mtxLock, SEM_INDEFINITE_WAIT);
      WinBeginPaint(handle, h_ps, nil);
      GpiBitBlt(h_ps, h_psMemory, 3, aptl[0], ROP_SRCCOPY, BBO_AND);
      WinEndPaint(h_ps);
      DosReleaseMutexSem(h_mtxLock);
      end;

  WM_CHAR: begin
      if (SHORT1FROMMP(parm1) and KC_KEYUP)>0 then
        { nothing to do }
      else if (SHORT2FROMMP(parm2) = VK_PAUSE) then
        ModelSuspended := not ModelSuspended;
      end;
      
  WM_QUIT: begin
      // clean up what we created
      DosKillThread(tidModel);
      DosCloseMutExSem(h_mtxLock);
      end;
      
  otherwise // keep this for fast exit
      window_func:= WinDefWindowProc(handle, mess, parm1, parm2);
      
  end; {case}
  
  window_func:= WinDefWindowProc(handle, mess, parm1, parm2);
end; {window_func}

