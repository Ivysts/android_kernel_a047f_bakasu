# Opt-in module staging. Runs only in zips made by add-module.sh.
if [ -f $AKHOME/optional-module/module.prop ]; then
	modid=$(sed -n 's/^id=//p' $AKHOME/optional-module/module.prop | tr -d '\r' | head -n1);
	if [ ! -d /data/adb/modules ]; then
		ui_print "- /data/adb/modules not found, module skipped";
	elif ! echo "$modid" | grep -qE '^[a-zA-Z][a-zA-Z0-9._-]+$'; then
		ui_print "- Invalid module id, module skipped";
	elif [ -e /data/adb/modules/$modid ]; then
		ui_print "- Module $modid already installed, left unchanged";
	elif cp -r $AKHOME/optional-module /data/adb/modules/$modid; then
		chown -R 0:0 /data/adb/modules/$modid;
		find /data/adb/modules/$modid -type d -exec chmod 755 {} +;
		find /data/adb/modules/$modid -type f -exec chmod 644 {} +;
		find /data/adb/modules/$modid -type f -name '*.sh' -exec chmod 755 {} +;
		ui_print "- Module $modid staged, active after reboot";
	else
		rm -rf /data/adb/modules/$modid;
		ui_print "- Could not copy module, skipped";
	fi;
fi;

