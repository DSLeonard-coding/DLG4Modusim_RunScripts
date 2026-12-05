// Doug Leonard, 2022 Estimates efficiencies by counting all hits where one of the multiple hits matches the energy.
// lgpl v2.1 NOT later.

// Presently no continuum subtraction, just a dumb count at the peak, works really well though for 60Co
// Probably needs side-band subtraction and verification with resolved spectral fit for other isotopes.

#ifndef QUICK_EFFS_H
#define QUICK_EFFS_H

#include <vector>
#include <iostream>
#include <map>
#include <string>
#include <memory>
using namespace std;

//Including header and main inline for convenience for now.
// configure it in quick_effs below
// move class def to a header and # include it for more general use.

class quick_effs {
public:
    void dir(string dir) { dir_ = dir; };
    void isos(vector<string> isos) { isos_ = isos; };
    void energies(string iso, vector<int> energies) { energies_[iso] = energies; };
    void dets(vector<int> dets) { dets_ = dets; };
    void max_multiplicity(int max) { max_multiplicity_ = max; };
    void print_effs(); // does the work.
private:
    vector<string> isos_; // comma separated file prefixes.
    map<string, vector<int>> energies_;
    // list all detectors, presently fixed for all sims processed
    // could make it a map too to get results for each detector from different sim.
    vector<int> dets_;
    string dir_;
    int max_multiplicity_{3}; // consider events with all multiplicity less than this.
};


inline void quick_effs::print_effs() {
    TCanvas c1;
    c1.cd();
    c1.SetBatch(kTRUE);
    for (auto det : dets_) {
        cout << "Detector: " << det << endl;
        string det_ch = to_string(det);
        string filename = "det" + det_ch + ".eff";
        ofstream eff_file;
        eff_file.open(filename);
        eff_file << setw(15) << "energy"
            << setw(15) << "efficiency"
            << setw(15) << "     +/-"
            << setw(10) << "counts"
            << setw(10) << "events" << endl;

        for (auto iso : isos_) {
            cout << "    Iso: " << iso << endl;
            bool first = true;
            string files;
            unique_ptr<TChain> chain = (unique_ptr<TChain>)(new TChain());
            if (first) {
                files = dir_ + "/" + iso + "_*.root";
                chain.reset(new TChain("event_tree"));
                chain->Add(files.c_str());
                first = false;
            }
            int events = chain->GetEntries("eventType==3");
            cout << setw(15) << "energy"
                << setw(15) << "efficiency"
                << setw(15) << "     +/-"
                << setw(10) << "counts"
                << setw(10) << "events" << endl;
            for (auto energy : energies_["Co60"]) {
                int counts = 0;
                string le = to_string((energy - 1.0) / 1000);
                string he = to_string((energy + 1.0) / 1000);
                // better, yet, we should repeat for left and right side bands, and do proper subtraction.
                for (int i = 0; i < max_multiplicity_; i++) {
                    string chn = to_string(i);
                    string cutstring = "fCell[" + chn + "].Index==" + det_ch + " && Edep[" + chn +
                                       "]>" + le + " && Edep[" + chn + "] <" + he;
                    TCut cut = TCut(cutstring.c_str());
                    counts += chain->Draw(("Edep[" + chn + "]").c_str(), cut);
                }
                double efficiency = (double)counts / events;
                // uncertainty is binomial, but approximate as Gaussian in low eff regime:
                double deff = (double)pow(counts, 0.5) / events;
                cout << setw(15) << energy
                    << setw(15) << efficiency
                    << setw(15) << deff
                    << setw(10) << counts
                    << setw(10) << events << endl;
                eff_file << setw(15) << energy
                    << setw(15) << efficiency
                    << setw(15) << deff
                    << setw(10) << counts
                    << setw(10) << events << endl;
            }
            eff_file.close();
        }
    }
}

#endif // end of header gaurd.


