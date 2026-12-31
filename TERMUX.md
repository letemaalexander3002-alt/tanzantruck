# Kujenga kwa Termux
1. pkg update && pkg install git gh unzip
2. termux-setup-storage
3. mkdir ~/tt && cd ~/tt && unzip ~/storage/downloads/TanzanTruck_Godot.zip
4. gh auth login   (GitHub.com > HTTPS > Login with browser)
5. gh auth setup-git
6. git config --global user.name "Jina lako"
   git config --global user.email "email@yako"
7. git init -b main && git add -A && git commit -m v0.4
8. gh repo create tanzantruck --private --source=. --push
9. gh run watch      (subiri iishe)
10. gh run download -n apk -D ~/storage/downloads/tt
Kisha fungua APK kwenye Downloads/tt na uruhusu "Install unknown apps".
Ikishindikana: gh run view --log-failed > ~/storage/downloads/kosa.txt
Baada ya marekebisho: git add -A && git commit -m marekebisho && git push
