import os
import re

directory = "/home/mahmoud-elsaied/Desktop/my-apps/web/app"

for root, dirs, files in os.walk(directory):
    for file in files:
        if file.endswith(".vue"):
            path = os.path.join(root, file)
            with open(path, "r", encoding="utf-8") as f:
                content = f.read()
            
            # Replace :options with :items inside <USelect ... >
            pattern = re.compile(r'(<USelect[^>]*?):options=')
            new_content = pattern.sub(r'\1:items=', content)
            
            if new_content != content:
                with open(path, "w", encoding="utf-8") as f:
                    f.write(new_content)
                print(f"Fixed USelect in {path}")