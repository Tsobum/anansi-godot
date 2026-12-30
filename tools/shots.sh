#!/usr/bin/env bash
# Screenshots of the game. Usage: tools/shots.sh <folder> [name ...]   (names: see below; "spike-*" are the speed test's views)
cd "$(dirname "$0")/.."
out=$1; shift
shot() { # name, screen, scene, options
  xvfb-run -a -s "-screen 0 $2x24" timeout 100 "${GODOT:-godot}" --audio-driver Dummy --resolution "$2" $3 -- "--shot=$out/$1.png" "${@:4}" 2>&1 | grep -E 'SCRIPT ERROR|SHADER ERROR|^ERROR|res:.*[0-9]\)' | head -8
}
all="start town raid boss phone phone-build phone-quests phone-quest phone-boss place wheel models farms spike-realm"
for n in ${@:-$all}; do
  case $n in
    start) shot $n 1280x720 "" --scene=start ;;
    town) shot $n 1280x720 "" --scene=town --zoom=34 ;;
    raid) shot $n 1280x720 "" --scene=raid --zoom=24 ;;
    boss) shot $n 1280x720 "" --scene=boss --zoom=22 ;;
    river) shot $n 1280x720 "" --scene=town --river=-4 --zoom=26 ;;
    river-low) shot $n 1280x720 "" --scene=town --river=6 --zoom=13 ;;
    vista) shot $n 1280x720 "" --scene=town --river=0 --zoom=15 --tilt=-14 ;;
    vista-town) shot $n 1280x720 "" --scene=town --zoom=26 --tilt=-19 --turn=160 ;;
    phone-vista) shot $n 540x1170 "" --scene=town --river=2 --zoom=16 --tilt=-14 ;;
    realm) shot $n 1280x720 "" --scene=town --zoom=62 ;;
    phone-river) shot $n 540x1170 "" --scene=town --river=2 --zoom=22 ;;
    phone) shot $n 540x1170 "" --scene=town --zoom=30 ;;
    phone-build) shot $n 540x1170 "" --scene=town --page=build ;;
    phone-quests) shot $n 540x1170 "" --scene=town --page=quests ;;
    phone-boss) shot $n 540x1170 "" --scene=boss --zoom=22 ;;
    phone-quest) shot $n 540x1170 "" --scene=town --page=quest ;;
    place) shot $n 540x1170 "" --scene=town --place=inn --routes ;;
    models) shot $n 1280x720 "" --models --zoom=11 ;;
    models-back) shot $n 1280x720 "" --models --zoom=11 --turn=180 ;;
    models-mid) shot $n 1280x720 "" --models --zoom=26 ;;
    models-far) shot $n 1280x720 "" --models --zoom=62 ;;
    night) shot $n 1280x720 "" --models --zoom=13 --season=1 --clock=0.0 ;;
    winter) shot $n 1280x720 "" --models --zoom=16 --season=3 --sky=snow ;;
    rain) shot $n 1280x720 "" --models --zoom=16 --season=1 --sky=rain ;;
    trees) shot $n 1280x720 "" --models=trees --zoom=11 ;;
    houses) shot $n 1280x720 "" --models=houses --zoom=13 --clock=0.42 ;;
    houses-back) shot $n 1280x720 "" --models=houses --zoom=13 --turn=180 --clock=0.42 ;;
    houses-night) shot $n 1280x720 "" --models=houses --zoom=12 --clock=0.0 ;;
    houses-winter) shot $n 1280x720 "" --models=houses --zoom=13 --season=3 --sky=snow ;;
    gardens) shot $n 1280x720 "" --models=gardens --zoom=9 --clock=0.42 ;;
    gardens-back) shot $n 1280x720 "" --models=gardens --zoom=9 --turn=180 --clock=0.42 ;;
    gardens-night) shot $n 1280x720 "" --models=gardens --zoom=9 --clock=0.0 ;;
    gardens-autumn) shot $n 1280x720 "" --models=gardens --zoom=9 --season=2 --clock=0.42 ;;
    gardens-winter) shot $n 1280x720 "" --models=gardens --zoom=9 --season=3 --clock=0.42 ;;
    arenas) shot $n 1280x720 "" --models=arenas --zoom=17 --clock=0.42 ;;
    arenas-back) shot $n 1280x720 "" --models=arenas --zoom=17 --turn=180 --clock=0.42 ;;
    arenas-night) shot $n 1280x720 "" --models=arenas --zoom=17 --clock=0.0 ;;
    arenas-winter) shot $n 1280x720 "" --models=arenas --zoom=17 --season=3 --clock=0.42 ;;
    markets) shot $n 1280x720 "" --models=markets --zoom=9 --clock=0.42 ;;
    markets-back) shot $n 1280x720 "" --models=markets --zoom=9 --turn=180 --clock=0.42 ;;
    markets-night) shot $n 1280x720 "" --models=markets --zoom=9 --clock=0.0 ;;
    markets-winter) shot $n 1280x720 "" --models=markets --zoom=9 --season=3 --clock=0.42 ;;
    woods) shot $n 1280x720 "" --models=woods --zoom=9 --clock=0.42 ;;
    woods-back) shot $n 1280x720 "" --models=woods --zoom=9 --turn=180 --clock=0.42 ;;
    woods-night) shot $n 1280x720 "" --models=woods --zoom=9 --clock=0.0 ;;
    woods-autumn) shot $n 1280x720 "" --models=woods --zoom=9 --season=2 --clock=0.42 ;;
    woods-winter) shot $n 1280x720 "" --models=woods --zoom=9 --season=3 --clock=0.42 ;;
    temples) shot $n 1280x720 "" --models=temples --zoom=9 --clock=0.42 ;;
    temples-back) shot $n 1280x720 "" --models=temples --zoom=9 --turn=180 --clock=0.42 ;;
    temples-night) shot $n 1280x720 "" --models=temples --zoom=9 --clock=0.0 ;;
    temples-autumn) shot $n 1280x720 "" --models=temples --zoom=9 --season=2 --clock=0.42 ;;
    temples-winter) shot $n 1280x720 "" --models=temples --zoom=9 --season=3 --clock=0.42 ;;
    clerics) shot $n 1280x720 "" --models=clerics --zoom=6 --clock=0.42 ;;
    clerics-back) shot $n 1280x720 "" --models=clerics --zoom=6 --turn=180 --clock=0.42 ;;
    clerics-night) shot $n 1280x720 "" --models=clerics --zoom=6 --clock=0.0 ;;
    clerics-autumn) shot $n 1280x720 "" --models=clerics --zoom=6 --season=2 --clock=0.42 ;;
    clerics-winter) shot $n 1280x720 "" --models=clerics --zoom=6 --season=3 --clock=0.42 ;;
    mages) shot $n 1280x720 "" --models=mages --zoom=6 --clock=0.42 ;;
    mages-back) shot $n 1280x720 "" --models=mages --zoom=6 --turn=180 --clock=0.42 ;;
    mages-night) shot $n 1280x720 "" --models=mages --zoom=6 --clock=0.0 ;;
    mages-autumn) shot $n 1280x720 "" --models=mages --zoom=6 --season=2 --clock=0.42 ;;
    mages-winter) shot $n 1280x720 "" --models=mages --zoom=6 --season=3 --clock=0.42 ;;
    inns) shot $n 1280x720 "" --models=inns --zoom=9 --clock=0.42 ;;
    inns-back) shot $n 1280x720 "" --models=inns --zoom=9 --turn=180 --clock=0.42 ;;
    inns-night) shot $n 1280x720 "" --models=inns --zoom=9 --clock=0.0 ;;
    inns-autumn) shot $n 1280x720 "" --models=inns --zoom=9 --season=2 --clock=0.42 ;;
    inns-winter) shot $n 1280x720 "" --models=inns --zoom=9 --season=3 --clock=0.42 ;;
    docks) shot $n 1280x720 "" --models=docks --zoom=11 --clock=0.42 ;;
    docks-back) shot $n 1280x720 "" --models=docks --zoom=11 --turn=180 --clock=0.42 ;;
    docks-night) shot $n 1280x720 "" --models=docks --zoom=11 --clock=0.0 ;;
    docks-autumn) shot $n 1280x720 "" --models=docks --zoom=11 --season=2 --clock=0.42 ;;
    docks-winter) shot $n 1280x720 "" --models=docks --zoom=11 --season=3 --clock=0.42 ;;
    granaries) shot $n 1280x720 "" --models=granaries --zoom=11 --clock=0.42 ;;
    granaries-back) shot $n 1280x720 "" --models=granaries --zoom=11 --turn=180 --clock=0.42 ;;
    granaries-night) shot $n 1280x720 "" --models=granaries --zoom=11 --clock=0.0 ;;
    granaries-autumn) shot $n 1280x720 "" --models=granaries --zoom=11 --season=2 --clock=0.42 ;;
    granaries-winter) shot $n 1280x720 "" --models=granaries --zoom=11 --season=3 --clock=0.42 ;;
    barracks) shot $n 1280x720 "" --models=barracks --zoom=11 --clock=0.42 ;;
    barracks-back) shot $n 1280x720 "" --models=barracks --zoom=11 --turn=180 --clock=0.42 ;;
    barracks-night) shot $n 1280x720 "" --models=barracks --zoom=11 --clock=0.0 ;;
    barracks-autumn) shot $n 1280x720 "" --models=barracks --zoom=11 --season=2 --clock=0.42 ;;
    barracks-winter) shot $n 1280x720 "" --models=barracks --zoom=11 --season=3 --clock=0.42 ;;
    mills) shot $n 1280x720 "" --models=mills --zoom=11 --clock=0.42 ;;
    mills-back) shot $n 1280x720 "" --models=mills --zoom=11 --turn=180 --clock=0.42 ;;
    mills-night) shot $n 1280x720 "" --models=mills --zoom=11 --clock=0.0 ;;
    mills-autumn) shot $n 1280x720 "" --models=mills --zoom=11 --season=2 --clock=0.42 ;;
    mills-winter) shot $n 1280x720 "" --models=mills --zoom=11 --season=3 --clock=0.42 ;;
    schools) shot $n 1280x720 "" --models=schools --zoom=14 --clock=0.42 ;;
    schools-back) shot $n 1280x720 "" --models=schools --zoom=14 --turn=180 --clock=0.42 ;;
    schools-night) shot $n 1280x720 "" --models=schools --zoom=14 --clock=0.0 ;;
    schools-autumn) shot $n 1280x720 "" --models=schools --zoom=14 --season=2 --clock=0.42 ;;
    schools-winter) shot $n 1280x720 "" --models=schools --zoom=14 --season=3 --clock=0.42 ;;
    scribes) shot $n 1280x720 "" --models=scribes --zoom=8 --clock=0.42 ;;
    scribes-back) shot $n 1280x720 "" --models=scribes --zoom=8 --turn=180 --clock=0.42 ;;
    scribes-night) shot $n 1280x720 "" --models=scribes --zoom=8 --clock=0.0 ;;
    scribes-autumn) shot $n 1280x720 "" --models=scribes --zoom=8 --season=2 --clock=0.42 ;;
    scribes-winter) shot $n 1280x720 "" --models=scribes --zoom=8 --season=3 --clock=0.42 ;;
    keeps) shot $n 1280x720 "" --models=keeps --zoom=14 --clock=0.42 ;;
    keeps-back) shot $n 1280x720 "" --models=keeps --zoom=14 --turn=180 --clock=0.42 ;;
    keeps-night) shot $n 1280x720 "" --models=keeps --zoom=14 --clock=0.0 ;;
    keeps-autumn) shot $n 1280x720 "" --models=keeps --zoom=14 --season=2 --clock=0.42 ;;
    keeps-winter) shot $n 1280x720 "" --models=keeps --zoom=14 --season=3 --clock=0.42 ;;
    mines) shot $n 1280x720 "" --models=mines --zoom=6 --clock=0.42 ;;
    mines-back) shot $n 1280x720 "" --models=mines --zoom=6 --turn=180 --clock=0.42 ;;
    mines-night) shot $n 1280x720 "" --models=mines --zoom=6 --clock=0.0 ;;
    mines-autumn) shot $n 1280x720 "" --models=mines --zoom=6 --season=2 --clock=0.42 ;;
    mines-winter) shot $n 1280x720 "" --models=mines --zoom=6 --season=3 --clock=0.42 ;;
    foresters) shot $n 1280x720 "" --models=foresters --zoom=6 --clock=0.42 ;;
    foresters-back) shot $n 1280x720 "" --models=foresters --zoom=6 --turn=180 --clock=0.42 ;;
    foresters-night) shot $n 1280x720 "" --models=foresters --zoom=6 --clock=0.0 ;;
    foresters-autumn) shot $n 1280x720 "" --models=foresters --zoom=6 --season=2 --clock=0.42 ;;
    foresters-winter) shot $n 1280x720 "" --models=foresters --zoom=6 --season=3 --clock=0.42 ;;
    forges) shot $n 1280x720 "" --models=forges --zoom=9 --clock=0.42 ;;
    forges-back) shot $n 1280x720 "" --models=forges --zoom=9 --turn=180 --clock=0.42 ;;
    forges-night) shot $n 1280x720 "" --models=forges --zoom=9 --clock=0.0 ;;
    forges-autumn) shot $n 1280x720 "" --models=forges --zoom=9 --season=2 --clock=0.42 ;;
    forges-winter) shot $n 1280x720 "" --models=forges --zoom=9 --season=3 --clock=0.42 ;;
    armories) shot $n 1280x720 "" --models=armories --zoom=9 --clock=0.42 ;;
    armories-back) shot $n 1280x720 "" --models=armories --zoom=9 --turn=180 --clock=0.42 ;;
    armories-night) shot $n 1280x720 "" --models=armories --zoom=9 --clock=0.0 ;;
    armories-autumn) shot $n 1280x720 "" --models=armories --zoom=9 --season=2 --clock=0.42 ;;
    armories-winter) shot $n 1280x720 "" --models=armories --zoom=9 --season=3 --clock=0.42 ;;
    farms) shot $n 1280x720 "" --models=farms --zoom=10 ;;
    models-dry) shot $n 1280x720 "" --models --zoom=11 --dry ;;
    farms-back) shot $n 1280x720 "" --models=farms --zoom=13 --turn=180 ;;
    hills) shot $n 1280x720 "" --models --zoom=80 ;;
    farms-mid) shot $n 1280x720 "" --models=farms --zoom=26 ;;
    farms-far) shot $n 1280x720 "" --models=farms --zoom=60 ;;
    hero) shot $n 540x1170 "" --scene=town --page=hero --gear=wpn_katana,uniq_drowplate,arm_kite_shield,acc_ring_might ;;
    hero-wide) shot $n 1280x720 "" --scene=town --page=hero --gear=wpn_katana,uniq_drowplate,arm_kite_shield,acc_ring_might ;;
    wheel) shot $n 540x1170 "" --scene=town --page=wheel ;;
    spike-*) shot $n 1280x800 res://game/spike.tscn --view="${n#spike-}" ;;
  esac &
  [ "$(jobs -r | wc -l)" -ge 3 ] && wait -n
done
wait
