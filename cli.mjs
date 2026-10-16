#!/usr/bin/env node
// win11-si-init · 交互式初始化器（零依赖）
// SI = Super Intelligence —— 让 Windows 11 一步到位成为 AI 开发工作站

import { spawn, spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { createInterface } from 'node:readline';

const ROOT = dirname(fileURLToPath(import.meta.url));
const SCRIPTS = join(ROOT, 'scripts');

const BANNER = `
  ╔═══════════════════════════════════════════╗
  ║   win11-si-init                            ║
  ║   Windows 11 → AI 开发工作站               ║
  ║   SI = Super Intelligence                  ║
  ╚═══════════════════════════════════════════╝`;

const MENU = `
  [1] 基础层（免管理员）：Terminal / Oh My Posh / 字体 / VS Code / Claude Code / Codex
  [2] 系统层（管理员）：Git / Node.js / gh / glab / WSL 3.x
  [3] 全部（先基础后系统）
  [4] 只看手册地址（不安装）
  [q] 退出`;

function ask(q) {
  return new Promise((res) => {
    const rl = createInterface({ input: process.stdin, output: process.stdout });
    rl.question(q, (a) => { rl.close(); res(a.trim()); });
  });
}

// 找 PowerShell：优先 pwsh 7，退回 Windows PowerShell 5.1
function findPS() {
  const { status } = spawnSync('pwsh -NoProfile -Command "exit 0"', { shell: true, stdio: 'ignore' });
  return status === 0 ? 'pwsh' : 'powershell';
}

function runScript(ps, script, elevate) {
  const file = join(SCRIPTS, script);
  if (elevate) {
    // 提权：新开管理员窗口运行
    const cmd = `Start-Process ${ps} -Verb RunAs -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File','${file}'`;
    spawn(ps, ['-NoProfile', '-Command', cmd], { stdio: 'inherit' });
    console.log(`\n  ⬆ 已请求管理员权限运行 ${script}（UAC 弹窗请批准）。\n`);
    return Promise.resolve();
  }
  return new Promise((resolve) => {
    const child = spawn(ps, ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', file], { stdio: 'inherit' });
    child.on('close', (code) => {
      console.log(`\n  ${code === 0 ? '✓' : '⚠'} ${script} 结束（退出码 ${code}）\n`);
      resolve();
    });
  });
}

async function main() {
  console.log(BANNER);

  if (process.platform !== 'win32') {
    console.error('\n  ✗ 本工具仅支持 Windows。手册：https://github.com/scstc/win11-si-init\n');
    process.exit(1);
  }

  console.log(MENU);
  const choice = await ask('\n  请选择: ');

  const ps = findPS();
  switch (choice) {
    case '1':
      await runScript(ps, 'install-basic.ps1', false);
      break;
    case '2': {
      const node = await ask('  Node 版本？[L]TS / [c]urrent（回车=LTS）: ');
      const extra = node.toLowerCase().startsWith('c') ? ' -Node Current' : '';
      // 系统层带参数：直接整条命令提权
      const file = join(SCRIPTS, 'install-admin.ps1');
      const cmd = `Start-Process ${ps} -Verb RunAs -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File','${file}'${extra ? `,'-Node','Current'` : ''}`;
      spawn(ps, ['-NoProfile', '-Command', cmd], { stdio: 'inherit' });
      console.log('\n  ⬆ 已请求管理员权限（UAC 弹窗请批准）。\n');
      break;
    }
    case '3':
      await runScript(ps, 'install-basic.ps1', false);
      console.log('\n  基础层完成。请重新运行本工具选择 [2] 安装系统层（需管理员）。\n');
      break;
    case '4':
    default:
      console.log('\n  手册：https://github.com/scstc/win11-si-init\n');
  }
}

main();
