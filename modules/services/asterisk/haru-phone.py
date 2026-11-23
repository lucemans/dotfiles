import asyncio
import json
import sys

from websockets.asyncio.client import connect

HANGUP, UUID, AUDIO, ERROR = 0x00, 0x01, 0x10, 0xFF
PHONE_RATE = 8000
SLIN_KINDS = {8000: 0x10, 12000: 0x11, 16000: 0x12, 24000: 0x13, 32000: 0x14, 44100: 0x15, 48000: 0x16, 96000: 0x17, 192000: 0x18}

START = {
    "type": "start",
    "sample_rate": PHONE_RATE,
    "voice": "jakob",
    "language": "en",
    "name": "Haru",
    "persona": "Haru answers the phone. Speaks in a calm, friendly voice, keeps answers short and asks questions back.",
    "situation": "A phone call: the caller has just dialled in to talk.",
    "backchannel": "mid",
    "speak_first": True,
}

# llama-swap loads the model before it answers the upgrade.
OPEN_TIMEOUT = 120


def message(kind, payload=b""):
    return bytes([kind]) + len(payload).to_bytes(2, "big") + payload


async def call(reader, writer, url):
    haru = None
    kind = None
    rate = None
    heard = bytearray()

    async def from_phone():
        while True:
            try:
                header = await reader.readexactly(3)
                payload = await reader.readexactly(int.from_bytes(header[1:], "big"))
            except asyncio.IncompleteReadError:
                return "phone closed"
            if header[0] == UUID:
                print(f"call {payload.hex()}", flush=True)
            elif header[0] in (HANGUP, ERROR):
                return f"phone sent {header[0]:#04x}"
            elif header[0] == AUDIO and haru:
                await haru.send(payload)
                # Each phone frame releases as much of Haru's audio as it lasts, so the phone's own clock paces the reply.
                size = len(payload) * rate // PHONE_RATE & ~1
                if heard:
                    writer.write(message(kind, heard[:size]))
                    del heard[:size]
                    await writer.drain()

    async def from_haru():
        nonlocal haru, kind, rate
        async with connect(url, open_timeout=OPEN_TIMEOUT) as socket:
            await socket.send(json.dumps(START))
            async for data in socket:
                if isinstance(data, bytes):
                    heard.extend(data)
                    continue
                event = json.loads(data)
                if event["type"] == "started":
                    rate = event["sample_rate"]
                    kind = SLIN_KINDS[rate]
                    haru = socket
                elif event["type"] == "error":
                    return f"haru error {event.get('error')}"
        return "haru closed"

    tasks = [asyncio.create_task(from_phone()), asyncio.create_task(from_haru())]
    done, pending = await asyncio.wait(tasks, return_when=asyncio.FIRST_COMPLETED)
    for task in pending:
        task.cancel()
    await asyncio.gather(*pending, return_exceptions=True)
    for task in done:
        print(f"call ended: {task.exception() or task.result()}", flush=True)
    if not writer.is_closing():
        writer.write(message(HANGUP))
        writer.close()


async def main(host, port, url):
    server = await asyncio.start_server(lambda reader, writer: call(reader, writer, url), host, int(port))
    async with server:
        await server.serve_forever()


asyncio.run(main(*sys.argv[1:]))
