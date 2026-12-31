#!/bin/bash

# input
rm -f aa.out aa.bmp bb.bmp

src=$1;

# BMP는 헤더/팔레트 등 메타데이터가 환경마다 달라지므로
# 바이트(cmp)가 아니라 디코딩한 픽셀로 비교한다.
# --tol 32 --ratio 0.01 : 1차 선별용 기준. 미세한 렌더링 편차는 통과시키고,
# 걸린 제출물은 아래 명령으로 차이 비율을 보고 직접 판단한다.
#   python3 bmpcmp.py --tol 32 --ratio 0.05 -v <제출>.bmp lab002aa.bmp
# 참고: 그래픽 백엔드(cairo vs Xlib)가 다르면 그림이 같아도 약 2.7% 차이가 난다.
BMPCMP="python3 $(dirname "$0")/bmpcmp.py --tol 32 --ratio 0.01"

echo $src

r $src > aa.out

succcnt=0
diff aa.out lab.out
if [[ $? == 0 ]];
then
	let "succcnt += 1"  # 카운터 증가.
fi

if test -f "aa.bmp"; then
	$BMPCMP aa.bmp lab002aa.bmp
	if [[ $? == 0 ]];
	then
		let "succcnt += 2"  # 카운터 증가.
	fi
fi


if test -f "bb.bmp"; then
	$BMPCMP bb.bmp lab002bb.bmp
	if [[ $? == 0 ]];
	then
		let "succcnt += 4"  # 카운터 증가.
	fi
fi


echo "Result: " $succcnt $src



