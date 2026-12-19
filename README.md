```
apt update && apt install -y wget screen && wget --prefer-family=IPv4 -O main.sh https://raw.githubusercontent.com/gigclone/script-prem/main/main.sh && chmod +x main.sh && screen -S install ./main.sh
```

Update:
```
wget --prefer-family=IPv4 -O update.sh "https://raw.githubusercontent.com/gigclone/script-prem/main/update.sh?v=$(date +%s)" && chmod +x update.sh && ./update.sh
```
