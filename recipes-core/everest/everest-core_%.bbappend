# When switching to a specific branch/remote of everest core, do that by
# choosing the meta-everest layer from that branch.
SRC_URI += "file://everest.service \
"

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

RDEPENDS:${PN} += "openssl-bin"

SRC_URI += " \
    file://01-everest-launch-flags.conf \
    file://02-led-boot-notification.conf \
    file://03-secc-certificate.conf \
    file://generate-secc-certificate.sh \
    file://0001-Drop-timestamp-from-logging.patch \
    file://0001-lib-everest-log-pretty-print-none-info-messages.patch \
    file://journalctl-alias.sh \
    file://exec-stop-post-handler.sh \
"

# we don't build bring up modules
DEPENDS:remove = "ftxui"
EXTRA_OECMAKE += " \
    -DEVEREST_EXCLUDE_DEPENDENCIES='ftxui' \
"

# we include the following EVerest API modules
# (all available ones except ev_board_support_API)
EVEREST_INCLUDE_API_MODULES = " \
    auth_consumer_API \
    auth_token_provider_API \
    auth_token_validator_API \
    charger_information_API \
    dc_external_derate_consumer_API \
    display_message_API \
    error_history_consumer_API \
    evse_board_support_API \
    evse_manager_consumer_API \
    evse_security_consumer_API \
    external_energy_limits_consumer_API \
    generic_error_raiser_API \
    isolation_monitor_API \
    ocpp_consumer_API \
    over_voltage_monitor_API \
    powermeter_API \
    power_supply_DC_API \
    session_cost_API \
    session_cost_consumer_API \
    session_storage_consumer_API \
    slac_API \
    system_API \
"

# don't build/include undesired modules: some of the everest-core modules do not make sense
# on our chargebyte embedded platforms, e.g. BSPs for other boards, javascript simulations
# or similar; so the following list defines which modules we want to have in our standard image
EVEREST_INCLUDE_MODULES = " \
    API \
    AST_DC650 \
    AcTemperatureDerating \
    Acrel_DJSF1352_RN \
    Auth \
    Bender_isoCHA425HV \
    CarloGavazzi_EM580 \
    ChargerInfo \
    DCSupplySimulator \
    DPM1000 \
    DZG_GSH01 \
    DoldRN5893 \
    DummyBankSessionTokenProvider \
    DummyTokenProvider \
    DummyTokenProviderManual \
    DummyTokenValidator \
    DummyV2G \
    EnergyManager \
    EnergyNode \
    ErrorHistory \
    EvAPI \
    EvManager \
    EvSlac \
    Evse15118D20 \
    EvseManager \
    EvseSecurity \
    EvseSlac \
    EvseV2G \
    GenericPowermeter \
    Huawei_R100040Gx \
    Huawei_V100R023C10 \
    IMDSimulator \
    InfyPower \
    InfyPower_BEG1K075G \
    IsabellenhuetteIemDcr \
    IsoMux \
    LemDCBM400600 \
    Linux_Systemd_Rauc \
    LocalAllowlistTokenValidator \
    McsDataLink \
    NxpNfcFrontendTokenProvider \
    OCPP \
    OCPP201 \
    OCPPmulti \
    OVMSimulator \
    PN532TokenProvider \
    PN7160TokenProvider \
    PacketSniffer \
    PersistentSessionStorage \
    PersistentStore \
    RpcApi \
    SerialCommHub \
    Setup \
    StaticISO15118VASProvider \
    Store \
    System \
    UUGreenPower_UR1000X0 \
    Winline \
    YamlStore \
    \
    ${EVEREST_INCLUDE_API_MODULES} \
"

EXTRA_OECMAKE += "-DEVEREST_INCLUDE_MODULES='${@";".join(d.getVar('EVEREST_INCLUDE_MODULES', True).split())}'"

do_install:append() {
    # cleanup installed config files
    rm -rf ${D}${sysconfdir}/everest/config*.yaml

    # remove bring-up stuff
    rm -rf ${D}${sysconfdir}/everest/bringup

    # create persistent state directory
    install -d -m 0755 ${D}${localstatedir}/lib/everest

    # remove unneeded files from image
    rm -rf ${D}${datadir}/everest/docker
    rm -rf ${D}${sysconfdir}/everest/run_tmux_helper.sh

    # install alias for journalctl convenience
    install -d ${D}${sysconfdir}/profile.d/
    install -m 0644 ${UNPACKDIR}/journalctl-alias.sh ${D}${sysconfdir}/profile.d/

    # install LED notification script
    install -d ${D}${libexecdir}/everest
    install -m 0755 ${UNPACKDIR}/exec-stop-post-handler.sh ${D}${libexecdir}/everest/

    # additional systemd configuration for everest.service
    install -d ${D}${systemd_system_unitdir}/everest.service.d/
    install -m 0644 ${UNPACKDIR}/01-everest-launch-flags.conf ${D}${systemd_system_unitdir}/everest.service.d/
    install -m 0644 ${UNPACKDIR}/02-led-boot-notification.conf ${D}${systemd_system_unitdir}/everest.service.d/
    install -m 0644 ${UNPACKDIR}/03-secc-certificate.conf ${D}${systemd_system_unitdir}/everest.service.d/

    install -d ${D}${libexecdir}/everest
    install -m 0755 ${UNPACKDIR}/generate-secc-certificate.sh ${D}${libexecdir}/everest/

    # allow OCPP201 to pick up its defaults from the distribution
    # /usr/share, while allowing users to overwrite the custom device
    # model in /var/lib/everest/ocpp201/component_config/custom (which does
    # not need to exist)
    # the ${datadir} link location is expected to exist
    ln -s ../../../../../../var/lib/everest/ocpp201/component_config/custom ${D}${datadir}/everest/modules/OCPP201/component_config/
}

FILES:${PN} += " \
    ${systemd_system_unitdir}/everest.service.d/* \
    ${libexecdir}/everest/exec-stop-post-handler.sh \
"

RDEPENDS:${PN} += "bsp-basefiles"
