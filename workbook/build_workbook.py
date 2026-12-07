from pathlib import Path
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.chart import LineChart, ScatterChart, Reference, Series

wb = Workbook()
H = Font(bold=True, size=13); B = Font(bold=True)
INP = PatternFill("solid", fgColor="FFF2CC")   # editable inputs
NOTE = Font(italic=True, color="555555")

def inp(ws, cell, v):
    ws[cell] = v; ws[cell].fill = INP

# ---------- Sheet 1: Ross 1911 ----------
ws = wb.active; ws.title = "Ross1911"
ws["A1"] = "Ross 1911: the static malaria equation and its critical value"; ws["A1"].font = H
ws["A2"] = ("Source: R. Ross, The Prevention of Malaria, 2nd ed. (John Murray, 1911), Notes §13, pp. 673–674. "
            "Constants below are Ross's own 1911 illustrative values (probable estimates), not measurements.")
ws["A2"].font = NOTE
ws["A3"] = "Yellow cells are editable inputs."; ws["A3"].font = NOTE
rows = [("N'  (Ross's mosquito constant N', as printed)", 0.0001016),
        ("r   (Ross's human recovery constant r, as printed)", 0.00000538),
        ("f", 0.25), ("f'", 1/3),
        ("b'  biting factor, per minute", 0.0001)]
for i, (lab, v) in enumerate(rows, start=5):
    ws[f"A{i}"] = lab; inp(ws, f"B{i}", v)
ws["A11"] = "B = N'/(b' f)";        ws["B11"] = "=B5/(B9*B7)"
ws["A12"] = "C = r/(b' f')";        ws["B12"] = "=B6/(B9*B8)"
ws["A13"] = "Critical value BC = N' r /(b'^2 f f')"; ws["B13"] = "=B5*B6/(B9^2*B7*B8)"; ws["A13"].font = B
ws["A14"] = "Coefficient N' r /(f f')  (Ross: 0.000,000,006,559,296)"; ws["B14"] = "=B5*B6/(B7*B8)"
ws["A15"] = "A = female Anophelines per man present at any one moment (Ross's definition, p. 674)"; ws["A15"].font = NOTE
ws["A16"] = "Your A:"; inp(ws, "B16", 1.0)
ws["A17"] = "z/p = (A − BC)/(A + C)   (Ross's equation (ag))"; ws["B17"] = "=(B16-B13)/(B16+B12)"
ws["A18"] = "Above critical value?"; ws["B18"] = '=IF(B16>B13,"yes: malaria can persist","no: below critical value")'

ws["D4"] = "Ross's table over b' (critical Anophelines per man)"; ws["D4"].font = B
ws["D5"] = "b' (/min)"; ws["E5"] = "BC"; ws["F5"] = "Ross's printed value"
for j, (bv, printed) in enumerate([(0.0001, 0.6559), (0.00005, None), (0.00002, None), (0.00001, 65.59)], start=6):
    inp(ws, f"D{j}", bv)
    ws[f"E{j}"] = f"=$B$5*$B$6/(D{j}^2*$B$7*$B$8)"
    ws[f"F{j}"] = printed if printed is not None else "—"
ws["D11"] = "Prevalence curve at the b' in B9"; ws["D11"].font = B
ws["D12"] = "A"; ws["E12"] = "z/p"
for k in range(21):
    r = 13 + k
    ws[f"D{r}"] = f"={k}*0.25"
    ws[f"E{r}"] = f"=(D{r}-$B$13)/(D{r}+$B$12)"
ch = ScatterChart(); ch.title = "Ross (ag): z/p against A"; ch.x_axis.title = "A"; ch.y_axis.title = "z/p"
s = Series(Reference(ws, min_col=5, min_row=13, max_row=33), Reference(ws, min_col=4, min_row=13, max_row=33), title="z/p")
ch.series.append(s); ch.height = 7; ch.width = 13
ws.add_chart(ch, "H4")
ws.column_dimensions["A"].width = 62; ws.column_dimensions["B"].width = 16
for c in "DEF": ws.column_dimensions[c].width = 14

# ---------- Sheet 2: mosquito–man iteration ----------
ws = wb.create_sheet("MosquitoMan")
ws["A1"] = "Discrete mosquito–man iteration (Euler step of a Ross–Macdonald-type model; modern, not Ross's 1911 equations)"; ws["A1"].font = H
ws["A2"] = "x' = x + h(m a b y (1−x) − r x),   y' = y + h(a c x (1−y) − μ y).   Same parameters as fortran/rossmac.f90."; ws["A2"].font = NOTE
labs = [("a  bites on humans per mosquito per day", 0.3), ("b  mosquito→human infection per bite", 0.5),
        ("c  human→mosquito infection per bite", 0.5), ("r  human recovery per day", 0.05),
        ("μ  mosquito death per day", 0.1), ("h  step (days)", 1), ("m (low)  mosquitoes per person", 0.15),
        ("m (high) mosquitoes per person", 1.0), ("x0 initial human prevalence", 0.01)]
for i, (lab, v) in enumerate(labs, start=4):
    ws[f"A{i}"] = lab; inp(ws, f"B{i}", v)
ws["A14"] = "Critical density r μ/(a² b c)"; ws["B14"] = "=B7*B8/(B4^2*B5*B6)"
ws["A15"] = "R0 (low m)  [Macdonald-style, later framing]"; ws["B15"] = "=B10*B4^2*B5*B6/(B7*B8)"
ws["A16"] = "R0 (high m)"; ws["B16"] = "=B11*B4^2*B5*B6/(B7*B8)"
ws["A17"] = "x* formula (high m), Lean xStar"; ws["B17"] = "=MAX(0,(B11*B4^2*B5*B6-B7*B8)/(B4*B6*(B7+B11*B4*B5)))"
ws["A18"] = "x at last step (high m)"; ws["A19"] = "x at last step (low m)"
hdr = ["day", "x (low m)", "y (low m)", "x (high m)", "y (high m)"]
for j, t in enumerate(hdr): ws.cell(row=3, column=4 + j, value=t).font = B
N = 600
ws["D4"] = 0; ws["E4"] = "=B12"; ws["F4"] = 0; ws["G4"] = "=B12"; ws["H4"] = 0
for k in range(1, N + 1):
    r = 4 + k; p = r - 1
    ws[f"D{r}"] = f"=D{p}+$B$9"
    ws[f"E{r}"] = f"=E{p}+$B$9*($B$10*$B$4*$B$5*F{p}*(1-E{p})-$B$7*E{p})"
    ws[f"F{r}"] = f"=F{p}+$B$9*($B$4*$B$6*E{p}*(1-F{p})-$B$8*F{p})"
    ws[f"G{r}"] = f"=G{p}+$B$9*($B$11*$B$4*$B$5*H{p}*(1-G{p})-$B$7*G{p})"
    ws[f"H{r}"] = f"=H{p}+$B$9*($B$4*$B$6*G{p}*(1-H{p})-$B$8*H{p})"
last = 4 + N
ws["B18"] = f"=G{last}"; ws["B19"] = f"=E{last}"
ch = LineChart(); ch.title = "Human prevalence x: below and above threshold"; ch.y_axis.title = "x"; ch.x_axis.title = "day"
ch.add_data(Reference(ws, min_col=5, min_row=3, max_row=last), titles_from_data=True)
ch.add_data(Reference(ws, min_col=7, min_row=3, max_row=last), titles_from_data=True)
ch.set_categories(Reference(ws, min_col=4, min_row=4, max_row=last)); ch.height = 8; ch.width = 15
ws.add_chart(ch, "J3")
ws.column_dimensions["A"].width = 46

# ---------- Sheet 3: SIR by Euler ----------
ws = wb.create_sheet("SIR")
ws["A1"] = "SIR by Euler steps (Kermack & McKendrick 1927, constant-rate special case)"; ws["A1"].font = H
for i, (lab, v) in enumerate([("β contact rate per day", 0.5), ("γ recovery rate per day", 0.25),
                              ("dt (days)", 0.5), ("S0", 0.999), ("I0", 0.001), ("R0 initial removed", 0)], start=3):
    ws[f"A{i}"] = lab; inp(ws, f"B{i}", v)
ws["A10"] = "S0·β/γ (threshold quantity)"; ws["B10"] = "=B6*B3/B4"; ws["A10"].font = B
ws["A11"] = "Epidemic grows initially?"; ws["B11"] = '=IF(B10>1,"yes (S0·β/γ > 1)","no")'
ws["A12"] = "Peak I (Euler)"; ws["A13"] = "Final R (Euler)"; ws["A14"] = "max |S+I+R − N0|"
ws["A15"] = "Invariant V = S + I − (γ/β) ln S, start"; ws["A16"] = "V at end (Euler; drifts, RK4 does not)"
for j, t in enumerate(["t", "S", "I", "R", "S+I+R"]): ws.cell(row=2, column=4 + j, value=t).font = B
M = 240
ws["D3"] = 0; ws["E3"] = "=B6"; ws["F3"] = "=B7"; ws["G3"] = "=B8"; ws["H3"] = "=E3+F3+G3"
for k in range(1, M + 1):
    r = 3 + k; p = r - 1
    ws[f"D{r}"] = f"=D{p}+$B$5"
    ws[f"E{r}"] = f"=E{p}-$B$5*$B$3*E{p}*F{p}"
    ws[f"F{r}"] = f"=F{p}+$B$5*($B$3*E{p}*F{p}-$B$4*F{p})"
    ws[f"G{r}"] = f"=G{p}+$B$5*$B$4*F{p}"
    ws[f"H{r}"] = f"=E{r}+F{r}+G{r}"
last = 3 + M
ws["B12"] = f"=MAX(F3:F{last})"; ws["B13"] = f"=G{last}"
ws["B14"] = f"=MAX(H3:H{last})-MIN(H3:H{last})"
ws["B15"] = "=E3+F3-B4/B3*LN(E3)"; ws["B16"] = f"=E{last}+F{last}-B4/B3*LN(E{last})"
ch = LineChart(); ch.title = "SIR (Euler)"; ch.x_axis.title = "t (days)"; ch.y_axis.title = "fraction"
ch.add_data(Reference(ws, min_col=5, max_col=7, min_row=2, max_row=last), titles_from_data=True)
ch.set_categories(Reference(ws, min_col=4, min_row=3, max_row=last)); ch.height = 8; ch.width = 15
ws.add_chart(ch, "J2")
ws.column_dimensions["A"].width = 44

# ---------- Sheet 4: R0, Macdonald framing ----------
ws = wb.create_sheet("R0_Macdonald")
ws["A1"] = "R0 in the Ross–Macdonald family — later framing (Macdonald, 1950s), not Ross's 1911 notation"; ws["A1"].font = H
ws["A2"] = "Incubation survival factor exp(−μ n) omitted, as in Chapter 5. Holds only under homogeneous mixing and constant rates."; ws["A2"].font = NOTE
for i, (lab, v) in enumerate([("m mosquitoes per person", 1.0), ("a bites on humans per mosquito per day", 0.3),
                              ("b", 0.5), ("c", 0.5), ("r", 0.05), ("μ", 0.1)], start=4):
    ws[f"A{i}"] = lab; inp(ws, f"B{i}", v)
ws["A11"] = "Leg mosquito→human  a b / μ"; ws["B11"] = "=B5*B6/B9"
ws["A12"] = "Leg human→mosquito  m a c / r"; ws["B12"] = "=B4*B5*B7/B8"
ws["A13"] = "R0 = product of legs = m a² b c/(r μ)"; ws["B13"] = "=B11*B12"; ws["A13"].font = B
ws["A14"] = "√R0 (next-generation convention)"; ws["B14"] = "=SQRT(B13)"
ws["A15"] = "Critical density r μ/(a² b c)"; ws["B15"] = "=B8*B9/(B5^2*B6*B7)"
ws["A16"] = "Endemic x* = (m − BC)/(m + C)  (Ross's shape)"; ws["B16"] = "=MAX(0,(B4-B15)/(B4+B8/(B5*B6)))"
ws["D3"] = "Biting rate enters squared"; ws["D3"].font = B
ws["D4"] = "a / k"; ws["E4"] = "k"; ws["F4"] = "R0"; ws["G4"] = "R0 / R0(k=1)"; ws["H4"] = "1/k²"
for j, kv in enumerate([1, 1.5, 2, 3, 4], start=5):
    inp(ws, f"E{j}", kv)
    ws[f"D{j}"] = f"=$B$5/E{j}"
    ws[f"F{j}"] = f"=$B$4*D{j}^2*$B$6*$B$7/($B$8*$B$9)"
    ws[f"G{j}"] = f"=F{j}/$F$5"
    ws[f"H{j}"] = f"=1/E{j}^2"
ws.column_dimensions["A"].width = 48
for c in "DEFGH": ws.column_dimensions[c].width = 13

wb.save(Path(__file__).resolve().parents[1] / "epidemics-workbook.xlsx")
print("saved")
