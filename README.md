# Home Assistant add-on

This folder contains a Home Assistant add-on scaffold for running the Lumicube daemon on Home Assistant OS.

The important bit is that the daemon runs inside an add-on container, so Home Assistant stays installed and unaffected.

## What it exposes

- `display.set` for the LED display surface.
- `screen.set_half_row`, `screen.draw_rectangle`, and `screen.write_text` for the screen surface.
- Any additional pixel-oriented module exposed by the firmware will also be reachable through the daemon REST API under `/api/v1/modules/...`.

## What to copy where

There are two pieces to install on Home Assistant OS:

1. The add-on itself.
	- Copy the contents of [homeassistant-addon](.) into a custom add-on repository or a local add-on folder.
	- The add-on needs these files at the repository root:
	  - `config.yaml`
	  - `Dockerfile`
	  - `rootfs/etc/services.d/lumicube/run`
2. The Home Assistant package file.
	- Copy [homeassistant/lumicube-package.yaml](../homeassistant/lumicube-package.yaml) into your HA config directory as `/config/packages/lumicube-package.yaml`.

If you do not use packages, you can paste the `rest_command` block from `homeassistant/lumicube-package.yaml` directly into `/config/configuration.yaml` instead.

## Step-by-step setup

### 1. Prepare the Home Assistant side

1. Open Home Assistant and make sure you can edit files in `/config`.
2. If you want to use packages, add this to `/config/configuration.yaml`:

	```yaml
	homeassistant:
	  packages: !include_dir_named packages
	```

3. Create the directory `/config/packages` if it does not already exist.
4. Copy [homeassistant/lumicube-package.yaml](../homeassistant/lumicube-package.yaml) to `/config/packages/lumicube-package.yaml`.

### 2. Install the add-on repository

1. Put the add-on files into a repository that Home Assistant can reach.
2. In Home Assistant, go to `Settings` -> `Add-ons` -> `Add-on Store`.
3. Open the menu and choose `Repositories`.
4. Add the URL for your custom add-on repository.
5. After the repository is added, open the `Lumicube Daemon` add-on.

### 3. Configure the add-on

1. Set `serial_device` to the UART device that is wired to the Lumicube.
2. The default value is `/dev/serial0`.
3. If that does not exist on your setup, try `/dev/ttyAMA0` or `/dev/ttyS0`.
4. Save the add-on configuration.

### 4. Start the add-on

1. Start the add-on from the add-on page.
2. Open the logs.
3. Wait for the daemon to finish booting.
4. You should see the web UI and API listening on port `8686`.

### 5. Verify the daemon

1. From Home Assistant, open `http://homeassistant.local:8686/`.
2. If that does not resolve, use your Home Assistant IP address instead, for example `http://192.168.1.50:8686/`.
3. Check that the API responds under `http://homeassistant.local:8686/api/v1/modules`.

### 6. Test a simple display action

1. Go to `Developer Tools` -> `Services`.
2. Choose `rest_command.lumicube_screen_write_text`.
3. Provide service data like this:

	```yaml
	x: 10
	y: 18
	text: Hello from Home Assistant
	size: 1
	colour: 16777215
	background_colour: 0
	```

4. Run the service and check the Lumicube display.

### 7. Test the LED display surface

1. Use `rest_command.lumicube_leds_set`.
2. The `led_payload` field must contain the JSON object expected by `display.set`.
3. Example shape:

	```yaml
	led_payload: '{"arguments":[{"0":16711680,"1":65280,"2":255}]}'
	```

4. Adjust the key numbers and colours to match the firmware layout you want.

## Recommended Home Assistant layout

The simplest layout is:

- `/config/configuration.yaml`
  - contains `homeassistant: packages: !include_dir_named packages`
- `/config/packages/lumicube-package.yaml`
  - contains the `rest_command` definitions

That keeps the Lumicube commands isolated and easy to remove later.

## Notes

- Do not run `install.py` on Home Assistant OS.
- `install.py` is for a normal Raspberry Pi Linux host and modifies the host environment.
- Home Assistant OS should only run the add-on container and the package file, not the full desktop installer.
- The add-on scaffold here is intentionally minimal. If you build it yourself, you may need to adjust the base image for your Pi architecture.

