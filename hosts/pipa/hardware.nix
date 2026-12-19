{ config, pkgs, lib, inputs, ... }:
{
    # use u-boot and systemd-boot instead of a custom script writing boot img to boot_a
    # flash u-boot to boot_a, modify gpt to mark cust as efi, mkfs.fat cust, mount cust on /boot
    # enable systemd-boot, config hardware.deviceTree, enable fwupd to upgrade u-boot
    boot.loader = {
        timeout = 0;
        systemd-boot.enable = true;
    };

    ## use the latest kernel nixos supports, patched with the xiaomi pipa patches
    ## (moved from packages/linux-pipa.nix; patches from postmarketOS pmaports,
    ##  ./patches/ holds copies adapted for the current latest kernel 7.3.9:
    ##  0001 keeps the upstream pipa.dts and the usb_1_qmpphy supply fix,
    ##  0006 drops the dsc_slice_per_pkt usage removed upstream and sets the
    ##  MIPI_DSI_MODE_DSC_ALL_SLICES_IN_PKT flag instead,
    ##  pmaports 0005 and 0011 are skipped entirely: DSC slice-per-packet
    ##  and the q6afe clk vote fix are already in 7.3.9)
    boot.kernelPackages = pkgs.linuxPackages_latest;
    boot.kernelPatches = [
        {
            name = "fsa4480-nodev-fix";
            patch = ./patches/fsa4480-nodev-fix.patch;
        }
        {
            name = "arm64-dts-qcom-sm8250-xiaomi-pipa";
            patch = ./patches/0001-arm64-dts-qcom-sm8250-xiaomi-pipa-Add-device-tree-fo.patch;
        }
        {
            name = "power-supply-qcom-pmic-fuel-gauge";
            patch = "${pkgs.pmports}/device/testing/linux-xiaomi-pipa/0002-power-supply-Add-driver-for-Qualcomm-PMIC-fuel-gauge.patch";
            structuredExtraConfig = {
                CHARGER_QCOM_SMB5 = lib.kernel.yes;
                BATTERY_QCOM_FG = lib.kernel.module;
            };
        }
        {
            name = "input-nt36523-touchscreen";
            patch = "${pkgs.pmports}/device/testing/linux-xiaomi-pipa/0003-Input-Add-nt36523-touchscreen-driver.patch";
            structuredExtraConfig = {
                TOUCHSCREEN_NT36523_SPI = lib.kernel.module;
                SPI_MT65XX = lib.kernel.no;
            };
        }
        {
            name = "drm-msm-dsi-sync-on-DSI0";
            patch = "${pkgs.pmports}/device/testing/linux-xiaomi-pipa/0004-drm-msm-dsi-change-sync-mode-to-sync-on-DSI0-rather-.patch";
        }
        {
            name = "drm-panel-novatek-nt36532";
            patch = ./patches/0006-drm-panel-Add-support-for-Novatek-NT36532-panel.patch;
            structuredExtraConfig = {
                DRM_PANEL_NOVATEK_NT36532 = lib.kernel.module;
            };
        }
        {
            name = "media-i2c-ov13b10-dt";
            patch = "${pkgs.pmports}/device/testing/linux-xiaomi-pipa/0007-drivers-media-i2c-ov13b10-add-device-tree-support-an.patch";
        }
        {
            name = "asoc-sm8250-tertiary-tdm";
            patch = "${pkgs.pmports}/device/testing/linux-xiaomi-pipa/0008-ASoC-qcom-sm8250-add-tertiary-tdm-support.patch";
        }
        {
            name = "asoc-codecs-aw88261-pipa-hacks";
            patch = "${pkgs.pmports}/device/testing/linux-xiaomi-pipa/0010-HACK-ASoC-codecs-aw88261-add-xiaomi-pipa-hacks.patch";
        }
        ## 0011 (q6afe fix clk vote response) was backported upstream:
        ## linux 7.3.9 already contains it, applying it again fails
        {
            name = "asoc-q6afe-pretend-AFE-vote";
            patch = "${pkgs.pmports}/device/testing/linux-xiaomi-pipa/0012-HACK-ASoC-qcom-qdsp6-q6afe-pretend-the-AFE-vote-didn.patch";
        }
        {
            name = "input-keyboard-xiaomi-nanosic-803";
            patch = "${pkgs.pmports}/device/testing/linux-xiaomi-pipa/0013-Input-keyboard-add-Xiaomi-Nanosic-803-keyboard.patch";
            structuredExtraConfig = {
                KEYBOARD_XIAOMI_NANOSIC803 = lib.kernel.module;
            };
        }
        {
            name = "power-supply-nuvolta-rx1665-wireless-charger";
            patch = "${pkgs.pmports}/device/testing/linux-xiaomi-pipa/0016-power-supply-add-nuvolta-rx1665-wireless-charger.patch";
            structuredExtraConfig = {
                FUDA_1665 = lib.kernel.module;
            };
        }
        {
            name = "arm64-dts-pipa-restrict-charging-5V";
            patch = "${pkgs.pmports}/device/testing/linux-xiaomi-pipa/0017-arm64-dts-qcom-pipa-restrict-charging-to-5-V.patch";
        }
        {
            name = "power-supply-pm8150b-float-voltage";
            patch = "${pkgs.pmports}/device/testing/linux-xiaomi-pipa/0018-power-supply-qcom_pm8150b-correct-float-voltage-programming.patch";
        }
    ];
    hardware.deviceTree = {
        enable = true;
        name = "qcom/sm8250-xiaomi-pipa-csot.dtb";
    };
    hardware.firmware = [ pkgs.linux-firmware pkgs.pipa-firmware ];
    boot.initrd = {
        availableKernelModules = [
            # bluetooth and camera only work in real rootfs
            #"hci_uart"
            #"qcom_camss"
            #"qcom_q6v5_pas"

            "apr"
            "bq25980_charger"
            "camcc_sm8250"
            "dm_cache_smq"
            "fastrpc"
            "fsa4480"
            "gpi"
            "gpio_keys_polled"
            "i2c_qcom_cci"
            "i2c_qcom_geni"
            "icc_bwmon"
            "icc_osm_l3"
            "ktz8866"
            "lattice_sysconfig_spi"
            "leds_qcom_flash"
            "leds_qcom_lpg"
            "llcc_qcom"
            "lpass_gfm_sm8250"
            "msm"
            "nanosic_803"
            "nt36523_ts"
            "nu1665"
            "ov13b10"
            "panel_novatek_nt36532"
            "pci_pwrctrl_pwrseq"
            "phy_qcom_qmp_combo"
            "phy_qcom_qmp_pcie"
            "phy_qcom_qmp_ufs"
            "phy_qcom_qmp_usb"
            "phy_qcom_qmp_usb_legacy"
            "phy_qcom_snps_femto_v2"
            "pinctrl_sm8250_lpass_lpi"
            "pwrseq_qcom_wcn"
            "q6adm"
            "q6afe"
            "q6afe_clocks"
            "q6afe_dai"
            "q6asm"
            "q6asm_dai"
            "q6core"
            "q6routing"
            "qcom_fg"
            "qcom_pmic_tcpm"
            "qcom_pon"
            "qcom_refgen_regulator"
            "qcom_rng"
            "qcom_spmi_adc5"
            "qcom_spmi_adc_tm5"
            "qcom_spmi_temp_alarm"
            "qcom_stats"
            "qcom_usb_vbus_regulator"
            "qcom_wdt"
            "qcom_wled"
            "qcomsmempart"
            # qcrypto removed: the QCE driver was marked BROKEN upstream in
            # linux 7.3 (races with the secure world), so the module is gone
            #"ramoops"
            "rcpufreq_dt"
            "rtc_pm8xxx"
            "sg2044_topsys"
            "snd_soc_aw88261"
            "snd_soc_lpass_rx_macro"
            "snd_soc_lpass_tx_macro"
            "snd_soc_lpass_va_macro"
            "snd_soc_lpass_wsa_macro"
            "snd_soc_sm8250"
            "snd_soc_wcd938x"
            "soundwire_qcom"
            "spi_geni_qcom"
            "ufs_qcom"
            "venus_core"
        ];
        extraFirmwarePaths = [
            "novatek/nt36532_tianma.bin"
            "novatek/nt36532_csot.bin"
            "qcom/sm8250/xiaomi/pipa/venus.mbn"
            "qcom/a650_sqe.fw"
            "qcom/a650_gmu.bin"
            "qcom/sm8250/xiaomi/pipa/a650_zap.mbn"
        ];
    };

    ## TODO: fix hibernation and resume
    boot.resumeDevice = "/dev/disk/by-partlabel/super";
    swapDevices = [{ device = "/dev/disk/by-partlabel/super"; }];

    #          "zswap.enabled=1" "zswap.compressor=zstd" "zswap.max_pool_percent=20" "zswap.shrinker_enabled=1"
    # fix orientation
    boot.kernelParams = [ "video=DSI-1:panel_orientation=right_side_up" ];
    services.udev.extraRules = ''
        SUBSYSTEM=="misc", KERNEL=="fastrpc-*",     ENV{ACCEL_MOUNT_MATRIX}+="0, 1, 0; -1, 0, 0; 0, 0, 1"
        SUBSYSTEM=="misc", KERNEL=="fastrpc-adsp*", ENV{IIO_SENSOR_PROXY_TYPE}+="ssc-accel ssc-proximity"
        SUBSYSTEM=="misc", KERNEL=="fastrpc-sdsp*", ENV{IIO_SENSOR_PROXY_TYPE}+="ssc-accel ssc-proximity"
    '';

    ## prevent switching slot
    systemd.services.qbootctl-mark-successful = {
        description = "Mark a successful boot";
        after = ["graphical.target"];
        wantedBy = ["graphical.target"];
        serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.qbootctl}/bin/qbootctl -m";
        };
    };

    services.fwupd.enable = true;
    hardware.graphics.enable = true;

    ## sensors
    hardware.sensor.iio.enable = true;
    systemd.services.hexagonrpc-sdsp = {
        description = "Hexagonrpcd SDSP Daemon to support Qualcomm Hexagon SDSP virtual filesystem";
        requires = ["dev-fastrpc\\x2dsdsp.device"];
        after = ["dev-fastrpc\\x2dsdsp.device"];
        requiredBy = ["iio-sensor-proxy.service"];
        before = ["iio-sensor-proxy.service"];
        serviceConfig = {
            ExecStart = with pkgs; ''
                ${hexagonrpc}/bin/hexagonrpcd -s -f /dev/fastrpc-sdsp -R ${pipa-firmware}/share/qcom/sm8250/Xiaomi/pipa
            '';
        };
    };

    ## audio
    services.pipewire.enable = false;
    services.pulseaudio.enable = true;
    environment.sessionVariables.ALSA_CONFIG_UCM2 = "${pkgs.pipa-device}/share/alsa/ucm2";

    ## bluetooth
    hardware.bluetooth.enable = true;
    services.udev.packages = with pkgs; [ bootmac ];
    systemd.packages = [ pkgs.bootmac ];

    ## filesystems
    klozher.tmpfs-on-root = {
        enable = true;
        persistDev = {
            device = "/dev/disk/by-partlabel/userdata";
            fsType = "f2fs";
            options = [ "compress_algorithm=zstd:6" "compress_chksum" "atgc" "gc_merge" "lazytime" ];
        };
    };
    fileSystems = {
        "/boot" = {
            device = "PARTLABEL=cust";
            fsType = "vfat";
            options = [ "fmask=0077" "dmask=0077" ];
        };
    };

    #systemd.network = {
    #    enable = false;
    #    # avoid renameing of wlan0 for bootmac to work
    #    links."10-wlan0".enable = true;
    #    links."10-wlan0".matchConfig.OriginalName = "wlan0";
    #    # enable dhcp in usb0
    #    networks."10-usb0".enable = true;
    #    networks."10-usb0".matchConfig.Name = "usb0";
    #    networks."10-usb0".address = [ "172.16.42.1/30" ];
    #    networks."10-usb0".networkConfig.DHCPServer = true;
    #    networks."10-usb0".dhcpServerConfig = {
    #        EmitDNS = false;
    #        EmitNTP = false;
    #        EmitSIP = false;
    #        EmitPOP3 = false;
    #        EmitSMTP = false;
    #        EmitLPR = false;
    #        EmitRouter = false;
    #        EmitTimezone = false;
    #        PersistLeases= false;
    #    };
    #};
    ## dhcp server port
    #networking.firewall.allowedUDPPorts = [67];
    ## disable random mac address
    #networking.networkmanager.wifi.scanRandMacAddress = false;
    networking.networkmanager.wifi.backend = "iwd";
    #kernelModules = [
    #    #for network interface usb0
    #    "g_ether"
    #];

}

