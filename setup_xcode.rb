#!/usr/bin/env ruby

require 'fileutils'

XCODE_ROOT = '/Users/david/Desktop/Coding Projects/TIRD/xcode_TIRD'
REPO_ROOT  = '/Users/david/Desktop/Coding Projects/TIRD'
XCODE_MAIN = File.join(XCODE_ROOT, 'xcode_TIRD')
REPO_MAIN  = File.join(REPO_ROOT, 'TIRD')

# ── Step 1: Delete generated stub files ──────────────────────────
puts "── Step 1: Delete stubs ──"
stubs = [
  File.join(XCODE_MAIN, 'ContentView.swift'),
  File.join(XCODE_MAIN, 'xcode_TIRDApp.swift'),
  File.join(XCODE_ROOT, 'TIRDShieldConfiguration', 'TIRDShieldConfiguration.swift'),
  File.join(XCODE_ROOT, 'TIRDShieldConfiguration', 'TIRDShieldConfigurationExtension.swift'),
  File.join(XCODE_ROOT, 'TIRDShieldAction', 'TIRDShieldAction.swift'),
  File.join(XCODE_ROOT, 'TIRDShieldAction', 'TIRDShieldActionExtension.swift'),
  File.join(XCODE_ROOT, 'TIRDDeviceActivityMonitor', 'TIRDDeviceActivityMonitor.swift'),
  File.join(XCODE_ROOT, 'TIRDDeviceActivityMonitor', 'TIRDDeviceActivityMonitorExtension.swift'),
]
stubs.each do |f|
  if File.exist?(f)
    File.delete(f)
    puts "  Deleted #{File.basename(f)}"
  else
    puts "  (#{File.basename(f)} already gone)"
  end
end

# ── Step 2: Copy main app source files (preserving structure) ─────
puts "\n── Step 2: Copy main app source files ──"
def copy_tree(src_dir, dst_dir)
  Dir.glob(File.join(src_dir, '**', '*')).each do |src|
    next if File.directory?(src)
    rel  = src.sub(src_dir + '/', '')
    dst  = File.join(dst_dir, rel)
    FileUtils.mkdir_p(File.dirname(dst))
    FileUtils.cp(src, dst)
    puts "  + #{rel}"
  end
end

copy_tree(REPO_MAIN, XCODE_MAIN)

# ── Step 3: Copy extension swift files ───────────────────────────
puts "\n── Step 3: Copy extension files ──"
[
  ['TIRDShieldConfiguration/ShieldConfigurationExtension.swift',   'TIRDShieldConfiguration/'],
  ['TIRDShieldAction/ShieldActionExtension.swift',                  'TIRDShieldAction/'],
  ['TIRDDeviceActivityMonitor/DeviceActivityMonitorExtension.swift','TIRDDeviceActivityMonitor/'],
  ['TIRDShieldConfiguration/TIRDShieldConfiguration.entitlements',  'TIRDShieldConfiguration/'],
  ['TIRDShieldAction/TIRDShieldAction.entitlements',                'TIRDShieldAction/'],
  ['TIRDDeviceActivityMonitor/TIRDDeviceActivityMonitor.entitlements','TIRDDeviceActivityMonitor/'],
].each do |src_rel, dst_rel|
  src = File.join(REPO_ROOT, src_rel)
  dst = File.join(XCODE_ROOT, dst_rel, File.basename(src_rel))
  FileUtils.cp(src, dst)
  puts "  + #{File.basename(src_rel)} → #{dst_rel}"
end

puts "\n✅ Done! Open Xcode → Product → Clean Build Folder → Cmd+B"
