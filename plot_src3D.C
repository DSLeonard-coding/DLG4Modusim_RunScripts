//TFile f("U238_1.root");
//f.Draw("PRIMARY.centroid_x:PRIMARY.centroid_y:PRIMARY.centroid_z");
{
gSystem->Exec("mkdir pngs");
TChain chain("event_tree");
chain.Add("Co60_*1.root");

TCanvas c1;
c1.cd();
chain.Draw("x0:y0:z0");
c1.Print("pngs/3D_src.png");

TCanvas c2;
c2.cd();
chain.Draw("x0:y0");
c2.Print("pngs/xy_src.png");

TCanvas c3;
c3.cd();
chain.Draw("x0:z0");
c3.Print("pngsxz_src.png");

TCanvas c4;
c4.cd();
chain.Draw("TGSD.TotEdep","TGSD.TotEdep>0.01");
c4.Print("pngs/TotEdep.png");

TCanvas c5;
c5.cd();
chain.Draw("fCell.Index");
c5.Print("pngs/Cellnum.png");


}

