#!/bin/bash

# Setup Complete Railway.app Kali Linux VM Package
# Tạo tất cả file cần thiết để deploy lên Railway
# Chạy: bash setup-railway-kali.sh

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

clear
echo -e "${GREEN}"
cat << "EOF"
╔═══════════════════════════════════════════════════╗
║  🚂 RAILWAY.APP KALI LINUX VM - COMPLETE SETUP   ║
║  Máy chủ ảo Kali Linux thật với link public      ║
╚═══════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

PROJECT_DIR="kali-vm-railway"

echo -e "${BLUE}[1/10] Tạo thư mục project...${NC}"
mkdir -p $PROJECT_DIR
cd $PROJECT_DIR

echo -e "${GREEN}✅ Created: $PROJECT_DIR${NC}"

# ==========================================
# FILE 1: Dockerfile
# ==========================================
echo ""
echo -e "${BLUE}[2/10] Tạo Dockerfile...${NC}"

cat > Dockerfile << 'DOCKERFILE'
FROM kasmweb/kali-rolling-desktop:1.14.0

# Maintainer
LABEL maintainer="Kali VM Railway"
LABEL description="Kali Linux Desktop in Browser"

# Environment variables
ENV VNC_PW=KaliSecure2024!
ENV VNC_RESOLUTION=1920x1080
ENV DEBIAN_FRONTEND=noninteractive

# Railway.app uses dynamic PORT, default to 6901
ENV PORT=6901

# Install additional security tools
USER root

RUN apt-get update && apt-get install -y \
    nmap \
    metasploit-framework \
    burpsuite \
    sqlmap \
    nikto \
    john \
    hydra \
    aircrack-ng \
    wireshark \
    netcat-traditional \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Security: Change default user password
RUN echo "kasm-user:KaliSecure2024!" | chpasswd

# Create workspace
RUN mkdir -p /home/kasm-user/workspace && \
    chown -R kasm-user:kasm-user /home/kasm-user/workspace

# Switch back to kasm user
USER 1000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:6901/ || exit 1

# Expose port
EXPOSE 6901

# Start VNC server
CMD ["/dockerstartup/vnc_startup.sh"]
DOCKERFILE

echo -e "${GREEN}✅ Dockerfile created${NC}"

# ==========================================
# FILE 2: railway.json
# ==========================================
echo ""
echo -e "${BLUE}[3/10] Tạo railway.json config...${NC}"

cat > railway.json << 'RAILWAY'
{
  "$schema": "https://railway.app/railway.schema.json",
  "build": {
    "builder": "DOCKERFILE",
    "dockerfilePath": "./Dockerfile"
  },
  "deploy": {
    "numReplicas": 1,
    "restartPolicyType": "ON_FAILURE",
    "restartPolicyMaxRetries": 5,
    "healthcheckPath": "/",
    "healthcheckTimeout": 100
  }
}
RAILWAY

echo -e "${GREEN}✅ railway.json created${NC}"

# ==========================================
# FILE 3: .dockerignore
# ==========================================
echo ""
echo -e "${BLUE}[4/10] Tạo .dockerignore...${NC}"

cat > .dockerignore << 'DOCKERIGNORE'
.git
.gitignore
README.md
.env
*.log
node_modules
DOCKERIGNORE

echo -e "${GREEN}✅ .dockerignore created${NC}"

# ==========================================
# FILE 4: README.md
# ==========================================
echo ""
echo -e "${BLUE}[5/10] Tạo README.md...${NC}"

cat > README.md << 'README'
# 🐉 Kali Linux Virtual Machine - Railway.app

**Máy chủ ảo Kali Linux Desktop chạy hoàn toàn trong browser**

![Kali Linux](https://www.kali.org/docs/brand/kali-logo.png)

## 🌟 Tính năng

✅ **Full Kali Linux Desktop** - XFCE Desktop Environment  
✅ **300+ Security Tools** - Nmap, Metasploit, Burp Suite, SQLMap...  
✅ **Browser-based Access** - Không cần cài đặt gì  
✅ **Secure Connection** - HTTPS/VNC qua web  
✅ **Persistent Session** - Làm việc liên tục  

## 🚀 Deploy trên Railway.app

### Cách 1: Deploy từ GitHub (Khuyến nghị)

1. **Fork/Clone repo này**
2. **Vào Railway.app**: https://railway.app
3. **Sign up** với GitHub
4. **New Project** → Deploy from GitHub repo
5. **Select repository** → Chọn repo này
6. **Deploy** → Đợi 5-10 phút
7. **Nhận link**: `https://your-app.up.railway.app`

### Cách 2: Deploy bằng Railway CLI

```bash
# Cài Railway CLI
npm install -g @railway/cli

# Login
railway login

# Deploy
railway init
railway up
```

## 🔑 Thông tin đăng nhập

**Default credentials:**
- Username: `kasm-user`
- Password: `KaliSecure2024!`

⚠️ **BẮT BUỘC đổi password sau lần đầu login!**

## 🛡️ Bảo mật

### Tính năng bảo mật được tích hợp:

1. **Strong Password**: Password mạnh mặc định
2. **HTTPS Only**: Kết nối được mã hóa
3. **No Root Access**: Chạy với user thường
4. **Isolated Container**: Môi trường độc lập
5. **Auto-restart**: Tự động khởi động lại nếu crash

### Khuyến nghị:

```bash
# 1. Đổi password ngay khi login
passwd

# 2. Tạo user mới
sudo adduser newuser
sudo usermod -aG sudo newuser

# 3. Disable default user
sudo usermod -L kasm-user

# 4. Cấu hình firewall (nếu cần)
sudo ufw enable
sudo ufw allow 6901/tcp
```

## 📊 Tools có sẵn

### Information Gathering
- nmap, nikto, whatweb, dnsenum, fierce

### Vulnerability Analysis  
- OpenVAS, sqlmap, wpscan

### Web Application Analysis
- Burp Suite, OWASP ZAP, dirb, gobuster

### Password Attacks
- John the Ripper, Hashcat, Hydra, Medusa

### Wireless Attacks
- Aircrack-ng, Reaver, Pixiewps

### Exploitation Tools
- Metasploit Framework, BeEF, SET

### Sniffing & Spoofing
- Wireshark, tcpdump, ettercap

### Post Exploitation
- Mimikatz, PowerSploit, Empire

## 💻 Sử dụng

### Truy cập VM

1. Mở link Railway cung cấp trong browser
2. Đợi load (có thể mất 30-60s lần đầu)
3. Login với credentials ở trên
4. Bạn sẽ thấy full Kali Linux Desktop!

### Các lệnh hữu ích

```bash
# Scan network
nmap -sn 192.168.1.0/24

# Web vulnerability scan
nikto -h target.com

# Password cracking
john --wordlist=/usr/share/wordlists/rockyou.txt hash.txt

# SQL injection test
sqlmap -u "http://target.com/page?id=1" --dbs

# Start Metasploit
msfconsole

# Burp Suite
java -jar /usr/bin/burpsuite
```

## ⚠️ Disclaimer

**QUAN TRỌNG:**

- ✅ Chỉ sử dụng trên hệ thống BẠN SỞ HỮU hoặc có QUYỀN TEST
- ✅ Tuân thủ luật pháp địa phương và quốc tế
- ❌ KHÔNG dùng cho mục đích bất hợp pháp
- ❌ KHÔNG tấn công hệ thống không có quyền

**Mọi hành động bất hợp pháp là trách nhiệm của người sử dụng.**

## 💰 Chi phí

**Railway.app Free Tier:**
- $5 credit/tháng miễn phí
- ~100-150 giờ sử dụng/tháng
- Tự động sleep sau 30 phút không hoạt động
- Wake up time: ~30 giây

**Pro Plan ($5/tháng):**
- $5 credit + usage-based billing
- Không giới hạn giờ sử dụng
- Faster wake up
- Priority support

## 🔧 Troubleshooting

### VM không kết nối?
- Kiểm tra Railway logs
- Đợi 60-90s sau khi deploy
- Refresh browser

### Performance chậm?
- Railway free tier có giới hạn CPU/RAM
- Nâng cấp lên Pro plan
- Restart service

### Mất kết nối?
- Railway sleep sau 30 phút không dùng
- Refresh để wake up
- Hoặc nâng cấp để tránh sleep

## 📞 Support

- Railway Docs: https://docs.railway.app
- Kali Linux Docs: https://www.kali.org/docs/
- GitHub Issues: [Link to your repo]

## 📄 License

MIT License - Free to use and modify

---

**Made with ❤️ for security researchers and penetration testers**

🔒 **Stay Ethical. Stay Legal.**
README

echo -e "${GREEN}✅ README.md created${NC}"

# ==========================================
# FILE 5: .gitignore
# ==========================================
echo ""
echo -e "${BLUE}[6/10] Tạo .gitignore...${NC}"

cat > .gitignore << 'GITIGNORE'
# Logs
*.log
npm-debug.log*

# Environment
.env
.env.local
.env.*.local

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Railway
.railway/
GITIGNORE

echo -e "${GREEN}✅ .gitignore created${NC}"

# ==========================================
# FILE 6: SECURITY.md
# ==========================================
echo ""
echo -e "${BLUE}[7/10] Tạo SECURITY.md...${NC}"

cat > SECURITY.md << 'SECURITY'
# 🔒 Security Policy

## Mục đích sử dụng

Máy ảo Kali Linux này được thiết kế cho:

✅ **Penetration Testing** với sự cho phép
✅ **Security Research** hợp pháp  
✅ **Ethical Hacking** và học tập
✅ **Bug Bounty Programs**
✅ **Network Security Testing** trên hệ thống riêng

## ⚠️ Cảnh báo bảo mật

### BẮT BUỘC phải làm sau khi deploy:

1. **Đổi password mặc định ngay lập tức**
   ```bash
   passwd
   ```

2. **Giới hạn truy cập nếu có thể**
   - Sử dụng VPN
   - IP whitelist (nếu Railway hỗ trợ)
   - Không chia sẻ link public

3. **Không lưu thông tin nhạy cảm**
   - API keys
   - Passwords
   - Private keys
   - Personal data

4. **Theo dõi logs thường xuyên**
   ```bash
   railway logs
   ```

## 🚨 Trách nhiệm người dùng

Người sử dụng HOÀN TOÀN chịu trách nhiệm về:

- Mọi hành động thực hiện từ VM này
- Tuân thủ luật pháp địa phương
- Thiệt hại gây ra từ việc sử dụng sai

## 📋 Checklist bảo mật

- [ ] Đã đổi password mặc định
- [ ] Chỉ test trên hệ thống có quyền
- [ ] Không chia sẻ credentials
- [ ] Không lưu data nhạy cảm
- [ ] Đã đọc và hiểu disclaimer
- [ ] Tuân thủ luật pháp

## 📞 Report Security Issues

Nếu phát hiện lỗ hổng bảo mật, vui lòng:
1. KHÔNG public trên GitHub Issues
2. Email trực tiếp: [your-email]
3. Mô tả chi tiết vấn đề
4. Đợi response trước khi tiết lộ

---

**Remember: With great power comes great responsibility** 🦸‍♂️
SECURITY

echo -e "${GREEN}✅ SECURITY.md created${NC}"

# ==========================================
# FILE 7: nixpacks.toml (Railway specific)
# ==========================================
echo ""
echo -e "${BLUE}[8/10] Tạo nixpacks.toml...${NC}"

cat > nixpacks.toml << 'NIXPACKS'
[phases.setup]
nixPkgs = ["..."]

[phases.build]

[phases.start]
cmd = "/dockerstartup/vnc_startup.sh"
NIXPACKS

echo -e "${GREEN}✅ nixpacks.toml created${NC}"

# ==========================================
# Initialize Git
# ==========================================
echo ""
echo -e "${BLUE}[9/10] Khởi tạo Git repository...${NC}"

git init
git add .
git commit -m "Initial commit: Kali Linux VM for Railway.app

- Full Kali Linux Desktop Environment
- 300+ Security Tools pre-installed
- Secure default configuration
- Browser-based access via VNC
- Ready for Railway.app deployment"

echo -e "${GREEN}✅ Git repository initialized${NC}"

# ==========================================
# Create deployment guide
# ==========================================
echo ""
echo -e "${BLUE}[10/10] Tạo DEPLOY_GUIDE.txt...${NC}"

cat > DEPLOY_GUIDE.txt << 'DEPLOY'
╔═══════════════════════════════════════════════════════╗
║     HƯỚNG DẪN DEPLOY KALI LINUX VM LÊN RAILWAY.APP   ║
╚═══════════════════════════════════════════════════════╝

📋 CHUẨN BỊ:
============
✅ Tài khoản GitHub
✅ Tài khoản Railway.app (free)
✅ Browser hiện đại (Chrome/Firefox)

🚀 BƯỚC 1: UPLOAD CODE LÊN GITHUB
==================================

1. Tạo repository mới trên GitHub:
   → Vào: https://github.com/new
   → Repository name: kali-vm-railway
   → Description: Kali Linux Virtual Machine
   → Public/Private: Tùy chọn
   → Bỏ qua README (đã có sẵn)
   → Create repository

2. Push code lên GitHub:
   
   cd kali-vm-railway
   git remote add origin https://github.com/YOUR_USERNAME/kali-vm-railway.git
   git branch -M main
   git push -u origin main

   (Thay YOUR_USERNAME bằng username GitHub của bạn)

🎯 BƯỚC 2: DEPLOY TRÊN RAILWAY.APP
===================================

1. Mở Railway.app:
   → https://railway.app

2. Sign Up/Login:
   → Click "Login with GitHub"
   → Authorize Railway

3. Tạo Project mới:
   → Click "New Project"
   → Chọn "Deploy from GitHub repo"
   → Authorize access to repositories
   → Chọn repository: kali-vm-railway

4. Configure:
   → Railway tự động detect Dockerfile
   → Không cần config thêm
   → Click "Deploy"

5. Đợi deployment:
   → Build time: ~10-15 phút (lần đầu)
   → Theo dõi logs để xem tiến trình
   → Status: Building → Deploying → Active

6. Lấy URL:
   → Click vào service
   → Tab "Settings"
   → Section "Domains"
   → Click "Generate Domain"
   → Copy URL: https://your-app.up.railway.app

🎉 BƯỚC 3: TRUY CẬP KALI VM
============================

1. Mở URL trong browser
   → Paste URL vừa copy
   → Đợi 30-60 giây load lần đầu

2. Login:
   → Username: kasm-user
   → Password: KaliSecure2024!

3. Desktop sẽ hiện ra:
   → Full Kali Linux Desktop
   → Có thể click, gõ lệnh như máy thật
   → Terminal: Click Applications → Terminal

🔧 QUẢN LÝ VÀ BẢO TRÌ
======================

XEM LOGS:
---------
Railway Dashboard → Project → Deployments → View Logs

RESTART SERVICE:
----------------
Railway Dashboard → Project → Settings → Restart

UPDATE CODE:
------------
1. Sửa code local
2. git add .
3. git commit -m "Update"
4. git push
→ Railway tự động deploy lại!

XÓA SERVICE:
------------
Railway Dashboard → Project → Settings → Delete Service

💰 CHI PHÍ
==========

FREE TIER:
- $5 credit/tháng
- ~100 giờ sử dụng
- Sleep sau 30 phút không dùng
- 1GB RAM, 1 vCPU

Đủ để:
✅ Học tập, thử nghiệm
✅ Pentesting ngắn hạn
✅ Lab exercises

⚠️ LƯU Ý QUAN TRỌNG
====================

1. ĐỔI PASSWORD NGAY:
   passwd

2. CHỈ TEST TRÊN HỆ THỐNG CÓ QUYỀN

3. KHÔNG LƯU DATA NHẠY CẢM

4. VM SẼ RESET KHI RESTART

5. TUÂN THỦ LUẬT PHÁP

📞 HỖ TRỢ
==========

Railway Docs: https://docs.railway.app
Railway Discord: https://discord.gg/railway
Kali Docs: https://www.kali.org/docs/

═══════════════════════════════════════════════════════

🎊 CHÚC MỪNG! BẠN ĐÃ CÓ KALI LINUX VM RỒI!

Hãy sử dụng có trách nhiệm và hợp pháp! 🛡️

═══════════════════════════════════════════════════════
DEPLOY

echo -e "${GREEN}✅ DEPLOY_GUIDE.txt created${NC}"

# ==========================================
# Final summary
# ==========================================
cd ..

echo ""
echo -e "${GREEN}"
cat << "EOF"
╔═══════════════════════════════════════════════════════╗
║              ✅ HOÀN TẤT CÀI ĐẶT!                     ║
╚═══════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo -e "${BLUE}📁 Project đã sẵn sàng tại:${NC} $(pwd)/$PROJECT_DIR"
echo ""

echo -e "${YELLOW}═══════════════════════════════════════════════${NC}"
echo -e "${GREEN}📋 FILES ĐÃ TẠO:${NC}"
echo -e "${YELLOW}═══════════════════════════════════════════════${NC}"
echo ""
ls -lah $PROJECT_DIR/
echo ""

echo -e "${YELLOW}═══════════════════════════════════════════════${NC}"
echo -e "${GREEN}🚀 BƯỚC TIẾP THEO:${NC}"
echo -e "${YELLOW}═══════════════════════════════════════════════${NC}"
echo ""

echo -e "${BLUE}1. ĐỌC HƯỚNG DẪN:${NC}"
echo "   cat $PROJECT_DIR/DEPLOY_GUIDE.txt"
echo ""

echo -e "${BLUE}2. UPLOAD LÊN GITHUB:${NC}"
echo "   cd $PROJECT_DIR"
echo "   git remote add origin https://github.com/YOUR_USERNAME/kali-vm-railway.git"
echo "   git push -u origin main"
echo ""

echo -e "${BLUE}3. DEPLOY TRÊN RAILWAY:${NC}"
echo "   → https://railway.app"
echo "   → New Project → Deploy from GitHub"
echo "   → Chọn repo vừa tạo"
echo ""

echo -e "${YELLOW}═══════════════════════════════════════════════${NC}"
echo -e "${GREEN}🔑 THÔNG TIN ĐĂNG NHẬP:${NC}"
echo -e "${YELLOW}═══════════════════════════════════════════════${NC}"
echo ""
echo "   Username: kasm-user"
echo "   Password: KaliSecure2024!"
echo ""
echo -e "${RED}   ⚠️  ĐỔI PASSWORD NGAY SAU KHI LOGIN!${NC}"
echo ""

echo -e "${YELLOW}═══════════════════════════════════════════════${NC}"
echo -e "${GREEN}💡 TIPS:${NC}"
echo -e "${YELLOW}═══════════════════════════════════════════════${NC}"
echo ""
echo "   ✅ Railway free: \$5/tháng = ~100 giờ"
echo "   ✅ VM sẽ sleep sau 30 phút không dùng"
echo "   ✅ Wake up: Chỉ mất 30 giây"
echo "   ✅ Logs: Railway dashboard"
echo ""

echo -e "${GREEN}🎉 Tất cả đã sẵn sàng! Chúc bạn thành công!${NC}"
echo ""
