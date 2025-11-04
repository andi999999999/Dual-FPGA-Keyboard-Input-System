# Dual-FPGA Keyboard Input System

This 2-person team project implements a keyboard input and cipher system across two Basys 3 FPGAs. All logic was developed from scratch in Verilog (no IP cores).

My primary contributions - the entire system for FPGA 1 and the communication protocol are contained in the `/DSM_project` folder.  

My part is split into 3 different operational levels, each having it's own functionality. Of these level 3 is the most sophisticated, which is why I'll be concentrating on level 3 in the following. The complete rundown and detailed explanation of the system can be found in the **3. Full Project Documentation** section at the end of this page.

## 1. High-Level System Architecture

The project is split into two systems on two FPGAs that communicate over a custom protocol. The overall data flow is:

1. User inputs and edits words on **FPGA 1 (My System)**.
2. FPGA 1 sends the plain-text word to **FPGA 2 (Partner's System)**.
3. FPGA 2 receives the word, performs a Polybius Square cipher, and can display it.
4. FPGA 2 sends the encoded cipher-text **back** to FPGA 1.
5. FPGA 1 receives the cipher-text, can display it and is able to switch back and forth between cipher-text and plain-text.

![High-Level-Architecture](Images/High-Level-Architecture.png)

## 2. My Core Contributions (FPGA 1 & Protocol)

My half of the project (`/DSM_project`) consists of a complete, stand-alone system designed to be highly modular. My responsibilities were:

* **Custom Inter-FPGA Protocol:** Designed a custom synchronous protocol from scratch. It uses a dedicated clock line (source-synchronous) and a "start-of-word" framing signal to manage the reliable, bi-directional transfer of data over the PMOD connector.
* **PS/2 Keyboard Interface:** FSM-based decoder to parse 11-bit PS/2 packets, designed and implemented from scratch.
* **On-Board Word Editor:** Logic to manage, edit, and store up to 8 words (4 letters each) in on-board registers.
* **Top-Level Module:** A top-level wrapper that manages system state by using configuration switches to multiplex between the three distinct operating levels, demonstrating a highly modular design.
* **7-Segment Display Driver:** Manages the display to show the current word or the returned cipher-text.

### My System's Block Diagrams

#### Top-Level Module
![Top-Level-Module](Images/Top-Level-Module.png) 

#### Level 3 Module
![Level-3-Top](Images/Level-3-Top.png) 

#### Inter-FPGA Communication: Receiver FSM
![Board-communication-Receiver-FSM](Images/Board-communication-Receiver-FSM.png)

#### PS/2 Keyboard FSM
![PS2-Keyboard-FSM](Images/PS2-Keyboard-FSM.png)

## 3. Full Project Documentation

A detailed technical report for the entire project - including all block diagrams, state machine diagrams and a full breakdown of both team members' contributions - is available here:

**[View Full Project Report (PDF)](./Project_report.pdf)**


## 4. Details for running the project:
Load both projects onto separate Basys 3 FPGAs. `/DSM_project` is for Keyboard Input, while `/engn4213_fpga_project` is for Polybius Input. For joint mode, connect a PMOD Cable from JC on the Polybius board to JA on the Keyboard board.