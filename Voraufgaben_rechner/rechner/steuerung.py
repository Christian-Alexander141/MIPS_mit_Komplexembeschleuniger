# Dies ist die minimale steuerung der variante 1
# d.h nur ein 32 bit ergebnissregister 
import time

#===inputs===
clk = 0
write = 0 
read = 0

#=== outputs ===
Statusbit=False


def steuerung(clk):
    global Statusbit
    # internes signal
    berechnung_start=False
    berechnung_fertig=False

    if clk == 1:
        if write == 1:
            # startet die berechnung und wartet auf das ergebnis
            berechnung_start = True
            if berechnung(berechnung_start):
                berechnung_fertig = True
                print("Berechnung erfolgreich: " + str(berechnung_fertig))


        elif read == 1:
            if read_mem():
                Statusbit = True
                print("Speicher erfolgreich gelesen. Statusbit: " + str(Statusbit))
            else:
                print ("Error: operation failed")

        else:
            print("ERROR: undefined state")


def berechnung(steuerbit):
    # wenn die berechnung fertig ist wird TRUE zurückgegeben, sonst FALSE
    # hier nur emulation
    time.sleep(2)
    # Berechnung erfolgreich durchgeführt und nun im speicher
    return True

def read_mem():
    # der speicherzugriff wird hier simuliert
    time.sleep(2)
    return True


def main():
    global write, read

    # Iteration 1: Berechnung starten
    print(f"\n--- Iteration 1: Berechnung ---")
    write = 1
    read = 0
    time.sleep(1)
    steuerung(1)
    write = 0
    time.sleep(1)
    steuerung(0)

    # Iteration 2: Ergebnis aus Speicher lesen
    print(f"\n--- Iteration 2: Speicher lesen ---")
    write = 0
    read = 1
    time.sleep(1)
    steuerung(1)
    read = 0
    time.sleep(1)
    steuerung(0)

    # Iteration 3: Wiederholung
    print(f"\n--- Iteration 3: Berechnung ---")
    write = 1
    read = 0
    time.sleep(1)
    steuerung(1)
    write = 0
    time.sleep(1)
    steuerung(0)

    print("\nProgramm beendet.")


if __name__ == "__main__":
    main()