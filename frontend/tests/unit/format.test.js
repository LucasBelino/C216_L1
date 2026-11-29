import { describe, expect, it } from "vitest";
import { describeExpiry, formatDate } from "../../src/format";

describe("formatDate", () => {
  it("converte a data da API para dd/mm/aaaa", () => {
    expect(formatDate("2027-08-01")).toBe("01/08/2027");
  });
});

describe("describeExpiry", () => {
  it.each([
    [-40, "Vencido há 40 dias"],
    [-1, "Venceu ontem"],
    [0, "Vence hoje"],
    [1, "Vence amanhã"],
    [11, "Vence em 11 dias"],
  ])("descreve %i dias", (days, text) => {
    expect(describeExpiry(days)).toBe(text);
  });
});
