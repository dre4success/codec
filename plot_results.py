import json
import sys
import matplotlib.pyplot as plt

if len(sys.argv) < 2:
    print("Usage: python3 plot_results.py report.json")
    sys.exit(1)

report_file = sys.argv[1]

with open(report_file, "r") as f:
    data = json.load(f)

# Group by codec
codecs = {}
for entry in data:
    codec = entry["codecName"]
    res = entry["resolution"]
    size_mb = entry["sizeBytes"] / (1024 * 1024)  # Convert to MB
    time_s = entry["encodeTimeSeconds"]

    if codec not in codecs:
        codecs[codec] = {"res": [], "size_mb": [], "time_s": []}
    codecs[codec]["res"].append(res)
    codecs[codec]["size_mb"].append(size_mb)
    codecs[codec]["time_s"].append(time_s)

# Plot file size vs resolution
plt.figure(figsize=(10, 6))
for codec, vals in codecs.items():
    plt.plot(vals["res"], vals["size_mb"], marker="o", label=codec)
plt.xlabel("Resolution")
plt.ylabel("File Size (MB)")
plt.title("File Size vs Resolution by Codec")
plt.legend()
plt.grid(True)
plt.savefig("size_vs_resolution.png")
plt.show()

# Plot encode time vs resolution
plt.figure(figsize=(10, 6))
for codec, vals in codecs.items():
    plt.plot(vals["res"], vals["time_s"], marker="o", label=codec)
plt.xlabel("Resolution")
plt.ylabel("Encode Time (s)")
plt.title("Encode Time vs Resolution by Codec")
plt.legend()
plt.grid(True)
plt.savefig("time_vs_resolution.png")
plt.show()
