#!/usr/bin/env bash

# variables
FILE_NAME="services.jar"
PATCHED_NAME="servicesPatched.jar"
MODULE_NAME="capture-protection-patcher"
APK_TOOL_VERSION="3.0.2"
APK_TOOL_URL="https://github.com/iBotPeaches/Apktool/releases/download/v$APK_TOOL_VERSION/apktool_$APK_TOOL_VERSION.jar"

cleanup() {
	rm -rf $MODULE_NAME/system/framework/services.jar
	rm -rf decompiled
	rm $FILE_NAME
}

echo -e \\nremoving old files\\n
cleanup
rm $ZIP_NAME
rm $PATCHED_NAME

if [ ! -f "tools/apktool.jar" ]; then
	echo -e downloading apktool
	mkdir tools
	wget $APK_TOOL_URL -O tools/apktool.jar
fi

echo -e \\npulling services\\n
adb pull /system/framework/services.jar

echo -e \\ndecompiling jar\\n
java -jar tools/apktool.jar d $FILE_NAME -o decompiled

SMALI_FILE=$(find . -name "WindowState.smali" | grep "com/android/server/wm/WindowState.smali")

echo -e \\npatching file $SMALI_FILE\\n

sed -i '/.method public isSecureLocked()Z/,/.end method/c\
.method public isSecureLocked()Z\
    .locals 1\
    const/4 v0, 0x0\
    return v0\
.end method' "$SMALI_FILE"


echo -e \\nbuilding jar\\n
java -jar tools/apktool.jar b decompiled -o $PATCHED_NAME

echo -e \\nmoving file to magisk module\\n
mv $PATCHED_NAME $MODULE_NAME/system/framework/services.jar

echo -e \\nzipping magisk module\\n
cd $MODULE_NAME
zip -r ../$MODULE_NAME.zip ./*
cd ..

echo -e \\ncleaning up build files
cleanup
