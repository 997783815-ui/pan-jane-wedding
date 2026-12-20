# 潘得呈 & Janejira 婚礼邀请函（正式版起步项目）

婚礼日期：2027-01-12（星期二）12:00  
地点：宜昌市夷陵区小溪塔千禧宴会厅

## 已包含
- Next.js App Router 网站，香槟金/豆沙粉/象牙白视觉
- Supabase PostgreSQL：RSVP、祝福留言、管理员角色
- Supabase Auth 管理员登录与后台回执列表
- Supabase Storage：婚礼相册图片上传（仅管理员上传）
- RLS 数据库策略：访客可提交回执、读取已审核祝福；不能读取宾客隐私
- `.env.example`、SQL migration、Vercel 部署说明

## 1. 创建 Supabase
1. 在 https://supabase.com/dashboard 创建项目。
2. 打开 SQL Editor，完整运行 `supabase/migrations/001_init.sql`。
3. 在 Project Settings → API / Connect 中复制 Project URL 与 Publishable key。
4. 在 Authentication → Users 中创建管理员用户（邮箱+密码）。
5. SQL Editor 运行以下语句，将该管理员邮箱加入管理员表（替换邮箱）：
   `insert into public.admins(user_id) select id from auth.users where email = '你的管理员邮箱';`
6. Storage 中会由 SQL migration 创建 `wedding-photos` bucket。上传权限仅管理员。

## 2. 本地运行
```bash
cp .env.example .env.local
# 填入 NEXT_PUBLIC_SUPABASE_URL 和 NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
npm install
npm run dev
```
打开 http://localhost:3000；后台地址 `/admin/login`。

## 3. Vercel 部署
1. 将项目上传到自己的 GitHub 私有仓库。
2. 在 https://vercel.com/new 导入仓库，Framework 选择 Next.js。
3. 在 Vercel Project → Settings → Environment Variables 添加：
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`
   - `NEXT_PUBLIC_SITE_URL`（部署域名）
4. Deploy。部署后将正式域名加入 Supabase Authentication → URL Configuration 的 Site URL 和 Redirect URLs。
5. 更新 `.env.local` 不会自动更新线上环境；环境变量修改后需重新部署。

## 4. 上线前必做
- 用真实手机测试提交回执、管理员登录、图片上传和删除。
- Supabase Auth 禁止公开注册；管理员账号由项目所有者手动创建。
- 检查 RLS 与 Storage policies；不要把 `service_role` / `secret key` 放进 `NEXT_PUBLIC_` 变量或前端代码。
- 公开网站只显示已审核祝福，不公开 RSVP 电话和名单。
- 目前未接入微信 JS-SDK 分享签名；微信内分享通常先使用网页标题/描述/OG 图，定制分享卡片需要公众号配置与服务端签名。
- 背景音乐需由新人提供拥有使用权的 MP3 文件，放入 `public/music/wedding-piano.mp3`；浏览器通常要求用户点击后才能播放。
- Open Graph 图片请将最终婚礼封面图放到 `public/og-wedding.jpg`，尺寸建议 1200×630。
- 请确认宴会厅准确地图 POI、停车政策、流程时间后再发出邀请。

## 5. 重要说明
本项目是可部署的代码起点，不代表已经创建了你的 Supabase 云项目或 Vercel 网站。需要你本人创建账号、项目并填写密钥。不要把密码或密钥发在聊天里。
