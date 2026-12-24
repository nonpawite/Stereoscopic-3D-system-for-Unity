# Stereoscopic 3D system for Unity 2019 and above, URP, and HDRP
![Stereo3D](Screenshot.png)

## This fork: Unity 6, URP, HDRP and quad-buffer stereo

Tested in December 2026 on Unity 6000.7.1f1. The `Stereo3D` folder is unchanged from upstream. It compiles with no errors on both pipelines.

| Pipeline | In the Editor (SideBySide) | Quad-buffer on a Quadro RTX 5000 (`Direct3D11` method, Windows build) |
| --- | --- | --- |
| URP 17.7 | Works | **Works** |
| HDRP 17.7 | Works | **Still testing**: a build is made but not yet run on the Quadro |

### Set up a Unity 6 project

1. Copy the `Stereo3D` folder into the project's `Assets` folder. The `.meta` files are committed, so the asset GUIDs stay the same in every project.
2. In Project Settings > Player > Other Settings for Windows, untick **Auto Graphics API for Windows** and keep only **Direct3D11**. Unity 6 defaults to Direct3D12. There, Stereo3D quietly switches the `Direct3D11` method to `Interlace_Horizontal`, and quad-buffer output never runs.
3. Add the `Stereo3D` component to the main camera. `Stereo3D/Editor/Defines.cs` detects URP or HDRP by itself and sets the `URP` or `HDRP` scripting define.
4. Set **Method** to `Direct3D11` for quad-buffer stereo. This method hands both eyes to the native plugin `Stereo3D/Plugins/x86_64/RenderingPlugin.dll`, which presents them through a DXGI stereo swap chain.

### Quad-buffer needs the right hardware

- A GPU and driver that offer DXGI stereo, with stereo turned on in the NVIDIA Control Panel, and a display or projector that accepts it. A Quadro RTX 5000 works. A GeForce RTX 3070 reports stereo off.
- To check a PC without Unity, run `powershell -ExecutionPolicy Bypass -File tools/check-stereo.ps1`. It must print `STEREO ON`.
- On a PC without quad-buffer, the `Direct3D11` method shows a black Game view in the Editor. That is expected there, not a fault.

### Developing on a PC without quad-buffer

Every method shares the same stereo cameras, separation and depth math. Only the final output differs. Develop with `Anaglyph_RedCyan` (red/cyan glasses) or `SideBySide`, and check the final output on the quad-buffer machine.

The settings panel (Numpad `0`) saves its settings, the method included, to `Application.persistentDataPath` on each machine. It loads them at start when `loadSettingsFromFile` is on, which is the default. So set the method in the scene to `Direct3D11`, then pick and save a different method once on a development PC. Each machine keeps its own.

### Notes for AI coding assistants

`Stereo3D/Scripts/Stereo3D.cs` is about 21,000 lines, so search it; don't read it whole. The settings that matter are near the top: `method`, the `Method` enum (`Direct3D11` = 13), `S3DEnabled`, `swapLR`, `userIPD`, `virtualIPD`, `matchUserIPD`, `FOV` and `loadSettingsFromFile`. The pipeline-specific code is behind `#if URP`, `#if HDRP` and `#if !(URP || HDRP)`.

I spent thousands of hours in virtual reality using the horizontal interleaved Stereo3D method with my Zalman polarized glasses and LG D2342P monitor, sometimes more than 12 hours per day without any problems with eyes. Stereo 3D even more healthy for the eyes as they not holding constant geometry focus on the screen plane like with mono image - in S3D eyes geometry focus dynamically changes in the full depth range dependent where you looking at from before a screen objects to infinity far behind a screen on distant objects, same as watching through a window to outdoor distant mountains or Starsky in a reality where eyes relaxing being on parallel axes. :sunglasses:

I love Stereoscopic 3D and don't want to see a mono image of the 3D world anymore, but using drivers like iZ3D, Tridef, Nvidia 3D Vision, etc was always a pain.
All of them have incorrect approaches in settings like Separation/Convergence which are valid only for fixed FOV(Field Of View), when FOV is changed then settings are ruined.
Also there are always problems with the not correct depth of shadows, post-process effects, etc, bad profiles for games. I also made fixes and profiles for games in the past.

I am good at understanding how Stereoscopic 3D works and made the correct system for Unity.  
Now I am using precision Stereo3D in my projects and enjoying it like never before.  

Move the `Stereo3D` folder to the Unity `Assets` folder or import `Stereo3D.unitypackage`.  
Just add C# script to any camera and go.  
Tested on Unity 2019 and 2020 with default render + Post Processing Stack v2, URP, and HDRP.  
More info in the script file.  

Default shortcut Keys: 
    Numpad `0` Show/Hide S3D settings panel. 
    Numpad `.` On/Off Stereo3D
    `Left Ctrl + Numpad `.` save S3D settings to `slot Name`.
    Hold Numpad `.` for 1 second to load S3D settings from `slot Name`.
    `Left Shift + Numpad `.` swap left-right cameras.
    Numpad `+`,`-` FOV tune.
    `Left Ctrl` + Numpad `+`,`-` Virtual IPD tune if unlocked from `User IPD`(`Match User IPD` unchecked).
    Hold `Left Shift` for a faster tune.

When launch, Monitor's Pixels Per Inch(PPI) should be autodetected and precision screen width will be calculated internally and settings should be in real millimeters, so you don't need to set `PPI` or `Pixel Pitch` manually if the `PPI` of your screen autodetected correctly. Sure, also Save/Load user settings should be implemented with a Unity project.  
Set `User IPD` to your own interpupillary distance(IPD) for a realistic view with infinity S3D depth.  
Uncheck `Match user IPD` and set `Virtual IPD`(Cameras IPD in the virtual world) larger than your own IPD for toy world effect and vice versa.  
`Screen Distance` will show how far from the screen your eyes should be(camera's point) where Real and Virtual FOV will match and you get a 100% realistic view. (Very important for Vehicle Simulators).

## License

This software is licensed under the terms of the [MIT](LICENSE).

The license file was added at revision [5b41b7f](https://github.com/Vital-Volkov/Stereoscopic-3D-system-for-Unity-2019-/commit/5b41b7f) on 2025-02-04, but you may consider that the license applies to all prior revisions as well.

## 💰 [Donate](https://donatr.ee/wital)
