export default {
  slow: async () => {
    await new Promise((r) => setTimeout(r, 5000));
    return { ok: true };
  },
};
