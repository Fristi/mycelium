EESchema Schematic File Version 4
EELAYER 30 0
EELAYER END
$Descr A4 11693 8268
encoding utf-8
Sheet 1 1
Title ""
Date ""
Rev ""
Comp ""
Comment1 ""
Comment2 ""
Comment3 ""
Comment4 ""
$EndDescr
$Comp
L Connector_Generic:Conn_01x02 J1
U 1 1 60510F0B
P 6200 2850
F 0 "J1" H 6280 2842 50  0000 L CNN
F 1 "Conn_01x02" H 6280 2751 50  0000 L CNN
F 2 "Connector_JST:JST_PH_B2B-PH-K_1x02_P2.00mm_Vertical" H 6200 2850 50  0001 C CNN
F 3 "~" H 6200 2850 50  0001 C CNN
	1    6200 2850
	1    0    0    -1  
$EndComp
$Comp
L power:GND #PWR0101
U 1 1 6051134A
P 5950 3050
F 0 "#PWR0101" H 5950 2800 50  0001 C CNN
F 1 "GND" H 5955 2877 50  0000 C CNN
F 2 "" H 5950 3050 50  0001 C CNN
F 3 "" H 5950 3050 50  0001 C CNN
	1    5950 3050
	1    0    0    -1  
$EndComp
Wire Wire Line
	5950 3050 5950 2950
Wire Wire Line
	5950 2950 6000 2950
Wire Wire Line
	5550 2850 6000 2850
Text Label 5600 2850 0    50   ~ 0
ELEMENT
$Comp
L Mechanical:MountingHole H1
U 1 1 60511DD6
P 5300 4100
F 0 "H1" H 5400 4146 50  0000 L CNN
F 1 "MountingHole" H 5400 4055 50  0000 L CNN
F 2 "MountingHole:MountingHole_2.2mm_M2_Pad" H 5300 4100 50  0001 C CNN
F 3 "~" H 5300 4100 50  0001 C CNN
	1    5300 4100
	1    0    0    -1  
$EndComp
$Comp
L Mechanical:MountingHole H2
U 1 1 60511F84
P 6250 4100
F 0 "H2" H 6350 4146 50  0000 L CNN
F 1 "MountingHole" H 6350 4055 50  0000 L CNN
F 2 "MountingHole:MountingHole_2.2mm_M2_Pad" H 6250 4100 50  0001 C CNN
F 3 "~" H 6250 4100 50  0001 C CNN
	1    6250 4100
	1    0    0    -1  
$EndComp
$EndSCHEMATC
