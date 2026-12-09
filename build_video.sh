#!/bin/bash
# build_video.sh — assembles Astral Age Sprint pilot (60s plan, 55.8s after fades)
# from the 4 original stills in stills/ into a vertical 1080x1920 MP4.
# 8 shots x 7.5s, slow Ken Burns zooms, 0.6s crossfades, original synth-pad score.
# Every shot is a frame of a shot that plays; nothing is a single-frame flash.
set -euo pipefail
cd "$(dirname "$0")"

S1=stills/media-generation-shot1-ridge-0-be08b235-5b38-46c9-8194-7033e5b38d0a.jpg
S2=stills/media-generation-shot2-pyramid-0-a3379d92-d345-4933-9c26-9fae736eff46.jpg
S3=stills/media-generation-shot3-staff-0-14872414-a82d-4bcf-afa6-5b38fe90ac62.jpg
S4=stills/media-generation-shot4-planet-0-e40e0da8-a0c5-4214-8c02-98b954005fa3.jpg

mkdir -p build
# shot <n> <image> <prefilter> <zoom-expr>
shot() {
  local n="$1" img="$2" pre="$3" z="$4"
  ffmpeg -v error -y -i "$img" -vf "${pre}scale=2160:3840,zoompan=z='${z}':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=225:s=1080x1920:fps=30" \
    -frames:v 225 -c:v libx264 -pix_fmt yuv420p -crf 20 -preset medium "build/shot${n}.mp4"
}

# 1 — opening: wide ridge, slow push-in on the traveller under the nebula
shot 1 "$S1" "" "1+0.12*on/224"
# 2 — chrome pyramid + sigil portal, push toward the portal
shot 2 "$S2" "" "1+0.16*on/224"
# 3 — traveller close-up with the crystal staff, gentle push-in
shot 3 "$S3" "" "1.03+0.12*on/224"
# 4 — ringed planet, slow pull-back to reveal the horizon
shot 4 "$S4" "" "1.15-0.15*on/224"
# 5 — detail of shot 1: constellation sky + crescent moon (top region)
shot 5 "$S1" "crop=720:1280:300:100," "1+0.10*on/224"
# 6 — detail of shot 2: the glowing portal + traveller (centre region)
shot 6 "$S2" "crop=720:1280:216:750," "1+0.12*on/224"
# 7 — detail of shot 3: crystal staff + gloved hand + hood (left region)
shot 7 "$S3" "crop=720:1280:60:500," "1+0.10*on/224"
# 8 — finale: wide planet shot again, traveller remembered at the end
shot 8 "$S4" "" "1.10-0.10*on/224"

# Crossfade chain: 8 x 7.5s clips, 0.6s fades -> 55.8s total
ffmpeg -v error -y \
  -i build/shot1.mp4 -i build/shot2.mp4 -i build/shot3.mp4 -i build/shot4.mp4 \
  -i build/shot5.mp4 -i build/shot6.mp4 -i build/shot7.mp4 -i build/shot8.mp4 \
  -filter_complex "\
[0][1]xfade=transition=fade:duration=0.6:offset=6.9[x1]; \
[x1][2]xfade=transition=fade:duration=0.6:offset=13.8[x2]; \
[x2][3]xfade=transition=fade:duration=0.6:offset=20.7[x3]; \
[x3][4]xfade=transition=fade:duration=0.6:offset=27.6[x4]; \
[x4][5]xfade=transition=fade:duration=0.6:offset=34.5[x5]; \
[x5][6]xfade=transition=fade:duration=0.6:offset=41.4[x6]; \
[x6][7]xfade=transition=fade:duration=0.6:offset=48.3[v]" \
  -map "[v]" -c:v libx264 -pix_fmt yuv420p -crf 20 -preset medium build/video_silent.mp4

# Original synth-pad score: layered sines (A1/A2/E3/A3/C#4/E4) with slow tremolo
# and echo for space, faded in/out. Synthesised here, no samples, no borrowed music.
ffmpeg -v error -y \
  -f lavfi -i "sine=frequency=55:duration=60" \
  -f lavfi -i "sine=frequency=110:duration=60" \
  -f lavfi -i "sine=frequency=164.81:duration=60" \
  -f lavfi -i "sine=frequency=220:duration=60" \
  -f lavfi -i "sine=frequency=277.18:duration=60" \
  -f lavfi -i "sine=frequency=329.63:duration=60" \
  -filter_complex "\
[0][1][2][3][4][5]amix=inputs=6:normalize=0,volume=0.16,tremolo=f=0.1:d=0.5, \
aecho=0.8:0.7:120|300:0.4|0.25,lowpass=f=1400,afade=t=in:st=0:d=3,afade=t=out:st=52.8:d=3[a]" \
  -map "[a]" -t 55.8 -c:a aac -b:a 160k build/score.m4a

# Mux picture + score
ffmpeg -v error -y -i build/video_silent.mp4 -i build/score.m4a \
  -map 0:v -map 1:a -c:v copy -c:a aac -b:a 160k -t 55.8 \
  -movflags +faststart video.mp4

echo "built video.mp4:"
ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_name,codec_type,width,height \
  -of default=noprint_wrappers=1 video.mp4
